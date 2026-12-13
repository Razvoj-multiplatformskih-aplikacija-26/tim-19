import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/local/local_database.dart';
import 'package:mobile/data/local_first_requests.dart';
import 'package:mobile/data/local_first_sessions.dart';

import 'local_first_fakes.dart';

/// Red, ključ, sukob i prijava bez mreže nad pravom lokalnom bazom (SQLite u memoriji).
void main() {
  late LocalDatabase database;
  late FakeServer server;
  late List<LocalFirstRequests> feeds;
  var keys = 0;

  LocalFirstRequests feedFor(User user) {
    final feed = LocalFirstRequests(
      database: database,
      requests: server,
      providers: server,
      user: user,
      newKey: () => 'k-${++keys}',
    );
    feeds.add(feed);
    return feed;
  }

  Future<RequestsSnapshot> latest(LocalFirstRequests feed) => feed.watch().first;

  Future<List<String>> queued(User user) async => [
    for (final p in await database.select(database.pendingOperations).get())
      if (p.userId == user.id.value) p.key,
  ];

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    database = LocalDatabase(NativeDatabase.memory());
    server = FakeServer([request('r-1'), request('r-2'), request('r-9', client: 'c-mila')]);
    feeds = [];
    keys = 0;
  });

  tearDown(() async {
    for (final feed in feeds) {
      await feed.dispose();
    }
    await database.close();
  });

  group('lokalna baza je izvor podataka', () {
    test('osvežavanje upisuje odgovor servera u bazu, a ekran ga dobija iz toka', () async {
      final feed = feedFor(sava);
      expect((await latest(feed)).hasData, isFalse);
      await feed.refresh();
      final last = await latest(feed);
      expect(last.requests.map((r) => r.id.value), ['r-1', 'r-2']);
      expect([last.refreshedAt, last.connection, last.refreshFailure], [isNotNull, ServerConnection.online, null]);
      expect(last.providers.keys, [markoProfile.id]);
    });

    test('kada osvežavanje ne uspe, poslednji podaci ostaju, uz razlog', () async {
      final feed = feedFor(sava);
      await feed.refresh();
      final refreshedAt = (await latest(feed)).refreshedAt;
      server.online = false;
      await feed.refresh();
      final last = await latest(feed);
      expect(last.requests, hasLength(2));
      expect(
        [last.refreshedAt, last.connection, last.refreshFailure],
        [refreshedAt, ServerConnection.offline, RepositoryFailure.unreachable],
      );
    });
  });

  group('operacija bez mreže, primenjena tačno jednom', () {
    test('otkazivanje bez mreže čeka u redu i odmah se vidi; posle povratka veze stiže jednom, sa ključem', () async {
      final feed = feedFor(sava);
      await feed.refresh();
      server.online = false;
      await feed.enqueue(RequestAction.cancel, request('r-1'));
      await feed.send();
      expect((await latest(feed)).pendingFor(const RequestId('r-1'))?.key, 'k-1');
      expect(server.statusOf('r-1'), RequestStatus.sent);

      server.online = true;
      await feed.refresh();
      final last = await latest(feed);
      expect(last.pending, isEmpty);
      expect(server.statusOf('r-1'), RequestStatus.cancelled);
      expect(server.effects, 1);
      expect(server.keys.toSet(), {'k-1'});
      expect(last.requests.firstWhere((r) => r.id.value == 'r-1').status, RequestStatus.cancelled);
    });

    test('izgubljen odgovor: ponovljeni pokušaj nosi isti ključ, a efekat je jedan', () async {
      final feed = feedFor(sava);
      await feed.refresh();
      server.loseNextAnswer = true;
      await feed.enqueue(RequestAction.cancel, request('r-1'));
      await feed.send();
      expect(await queued(sava), ['k-1']);
      await feed.send();
      expect(server.keys, ['k-1', 'k-1']);
      expect(server.effects, 1);
      expect(await queued(sava), isEmpty);
    });

    test('red preživi gašenje: nova instanca aplikacije šalje ono što je ostalo u bazi', () async {
      final before = feedFor(sava);
      server.online = false;
      await before.enqueue(RequestAction.cancel, request('r-2'));
      await before.send();
      await before.dispose();

      server.online = true;
      final after = feedFor(sava);
      await after.refresh();
      expect(server.statusOf('r-2'), RequestStatus.cancelled);
      expect(await queued(sava), isEmpty);
    });

    test('istekla prijava: red staje i čeka prijavu istog korisnika, ne briše se', () async {
      final feed = feedFor(sava);
      server.expired = true;
      await feed.enqueue(RequestAction.cancel, request('r-1'));
      await feed.send();
      expect(await queued(sava), ['k-1']);
      server.expired = false;
      await feed.send();
      expect(server.statusOf('r-1'), RequestStatus.sent, reason: 'ne šalje dok se korisnik ne prijavi');
      feed.resume();
      await feed.send();
      expect(server.statusOf('r-1'), RequestStatus.cancelled);
    });

    test('red se ne šalje u ime drugog korisnika koji se prijavio na istom uređaju', () async {
      server.online = false;
      final savas = feedFor(sava);
      await savas.enqueue(RequestAction.cancel, request('r-1'));
      await savas.send();
      await savas.dispose();

      server
        ..online = true
        ..session = mila;
      final milas = feedFor(mila);
      await milas.refresh();
      expect(server.keys, isEmpty);
      expect((await latest(milas)).pending, isEmpty);
      expect(await queued(sava), ['k-1']);
    });
  });

  group('sukob i odbijena operacija', () {
    test('pružalac je prihvatio dok je klijent bio bez mreže: operacija izlazi iz reda, stanje sa servera, '
        'razlog ostaje', () async {
      final feed = feedFor(sava);
      await feed.refresh();
      server.online = false;
      await feed.enqueue(RequestAction.cancel, request('r-1'));
      await feed.send();
      server
        ..change('r-1', RequestStatus.accepted)
        ..online = true;
      final rejections = <RejectedOperation>[];
      final subscription = feed.rejections.listen(rejections.add);
      await feed.send();
      await subscription.cancel();

      final last = await latest(feed);
      expect(last.pending, isEmpty);
      expect(last.requests.firstWhere((r) => r.id.value == 'r-1').status, RequestStatus.accepted);
      expect(last.rejections.single.reason, const StaleRequest(RequestStatus.accepted));
      expect(rejections.single.key, 'k-1');
      expect(server.effects, 0);

      // Ne šalje se ponovo.
      await feed.send();
      expect(server.keys, ['k-1']);

      await feed.acknowledge('k-1');
      expect((await latest(feed)).rejections, isEmpty);
    });

    test('ista namera: moderator je već otkazao, klijentova operacija uspeva bez novog efekta', () async {
      final feed = feedFor(sava);
      await feed.refresh();
      server.online = false;
      await feed.enqueue(RequestAction.cancel, request('r-2'));
      await feed.send();
      server
        ..change('r-2', RequestStatus.cancelled)
        ..online = true;
      await feed.send();
      final last = await latest(feed);
      expect([last.pending, last.rejections], [isEmpty, isEmpty]);
      expect(server.effects, 0);
    });

    test('pružalac bez mreže prihvata, a klijent je u međuvremenu otkazao: prihvatanje se odbija', () async {
      server.session = marko;
      final feed = feedFor(marko);
      await feed.refresh();
      server.online = false;
      await feed.enqueue(RequestAction.accept, request('r-1'));
      await feed.send();
      server
        ..change('r-1', RequestStatus.cancelled)
        ..online = true;
      await feed.send();
      final last = await latest(feed);
      expect(last.rejections.single.reason, const StaleRequest(RequestStatus.cancelled));
      expect(last.requests.firstWhere((r) => r.id.value == 'r-1').status, RequestStatus.cancelled);
    });
  });

  group('prijava bez mreže', () {
    late FakeSessions remote;
    late LocalFirstSessions sessions;

    Future<void> cancelOffline() async {
      server.online = false;
      final feed = feedFor(sava);
      await feed.enqueue(RequestAction.cancel, request('r-1'));
      await feed.send();
    }

    setUp(() async {
      remote = FakeSessions();
      sessions = LocalFirstSessions(remote: remote, database: database);
      await sessions.signIn(username: 'klijent1', password: 'x', app: ClientApp.mobile);
      await feedFor(sava).refresh();
    });

    test('pokretanje bez mreže otvara aplikaciju sa korisnikom poslednje prijave', () async {
      remote.online = false;
      expect(await sessions.current(), sava);
    });

    test('server kaže da prijave nema: podaci te prijave se brišu', () async {
      remote.user = null;
      expect(await sessions.current(), isNull);
      expect(await database.savedUser(), isNull);
      expect((await latest(feedFor(sava))).hasData, isFalse);
    });

    test('odjava bez mreže briše podatke prijave, a neposlate operacije ostaju za istog korisnika', () async {
      await cancelOffline();
      remote.online = false;
      await sessions.signOut();
      final left = await latest(feedFor(sava));
      expect([left.hasData, left.requests], [false, isEmpty]);
      expect(left.pending.single.key, 'k-1');
      expect(await database.savedUser(), isNull);
      expect(remote.signOuts, 1);
    });

    test('drugi korisnik na istom uređaju ne vidi podatke ni red prethodnog', () async {
      await cancelOffline();
      remote.online = true;
      await sessions.signIn(username: 'klijent2', password: 'x', app: ClientApp.mobile);
      expect(await database.savedUser(), mila);
      expect((await latest(feedFor(sava))).hasData, isFalse);
      final milas = await latest(feedFor(mila));
      expect([milas.requests, milas.pending], [isEmpty, isEmpty]);
      expect(await queued(sava), ['k-1']);
    });
  });
}
