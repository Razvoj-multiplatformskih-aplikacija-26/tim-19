import 'package:domain/domain.dart';
import 'package:sync/sync.dart';
import 'package:test/test.dart';

import 'fakes.dart';

void main() {
  late FakeServer server;
  late MemoryRequestsStore store;
  late DateTime now;
  late List<LocalFirstRequests> feeds;
  var keys = 0;

  LocalFirstRequests feedFor(User user) {
    final feed = LocalFirstRequests(
      store: store,
      requests: server,
      providers: server,
      user: user,
      now: () => now,
      newKey: () => 'k-${++keys}',
      probeEvery: const Duration(hours: 1),
    );
    feeds.add(feed);
    return feed;
  }

  /// Poslednje što je ekran dobio iz toka.
  Future<RequestsSnapshot> latest(LocalFirstRequests feed) async {
    await pumpEventQueue();
    return feed.watch().first.then((_) async {
      await pumpEventQueue();
      return feed.watch().firstWhere((_) => true);
    });
  }

  setUp(() {
    server = FakeServer([request('r-1'), request('r-2'), request('r-9', client: 'c-mila')]);
    store = MemoryRequestsStore();
    now = createdAt;
    feeds = [];
    keys = 0;
  });

  tearDown(() async {
    for (final feed in feeds) {
      await feed.dispose();
    }
  });

  group('lokalna baza je izvor podataka', () {
    test('osvežavanje upisuje odgovor servera u bazu, a ekran ga dobija iz toka', () async {
      final feed = feedFor(sava);
      final seen = <RequestsSnapshot>[];
      final subscription = feed.watch().listen(seen.add);
      await feed.refresh();
      await pumpEventQueue();
      await subscription.cancel();
      expect(seen.first.hasData, isFalse);
      final last = seen.last;
      expect(last.requests.map((r) => r.id.value), ['r-1', 'r-2']);
      expect([last.refreshedAt, last.connection, last.refreshFailure], [now, ServerConnection.online, null]);
      expect(last.providers.keys, [markoProfile.id]);
      expect(store.snapshotOf(sava.id).requests, hasLength(2));
    });

    test('kada osvežavanje ne uspe, poslednji podaci ostaju, uz razlog', () async {
      final feed = feedFor(sava);
      await feed.refresh();
      final refreshedAt = now;
      server.online = false;
      now = now.add(const Duration(minutes: 5));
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
      await pumpEventQueue();
      var last = await latest(feed);
      expect(last.pendingFor(const RequestId('r-1'))?.key, 'k-1');
      expect(server.statusOf('r-1'), RequestStatus.sent);

      server.online = true;
      now = now.add(const Duration(seconds: 3));
      await feed.flush();
      last = await latest(feed);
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
      await pumpEventQueue();
      expect((await store.pending(sava.id)).single.attempts, 1);
      now = now.add(const Duration(seconds: 3));
      await feed.flush();
      expect(server.keys, ['k-1', 'k-1']);
      expect(server.effects, 1);
      expect(await store.pending(sava.id), isEmpty);
    });

    test('pravilo ponavljanja: posle neuspeha sledeći pokušaj za 2 s, pa 4 s; ranije se ne šalje', () async {
      final feed = feedFor(sava);
      server.online = false;
      await feed.enqueue(RequestAction.cancel, request('r-1'));
      await pumpEventQueue();
      var waiting = (await store.pending(sava.id)).single;
      expect(
        [waiting.attempts, waiting.nextAttemptAt, waiting.lastFailure],
        [1, now.add(const Duration(seconds: 2)), RepositoryFailure.unreachable],
      );
      await feed.flush();
      expect((await store.pending(sava.id)).single.attempts, 1, reason: 'vreme za pokušaj još nije došlo');
      now = now.add(const Duration(seconds: 2));
      await feed.flush();
      waiting = (await store.pending(sava.id)).single;
      expect([waiting.attempts, waiting.nextAttemptAt], [2, now.add(const Duration(seconds: 4))]);
    });

    test('red preživi gašenje: nova instanca aplikacije šalje ono što je ostalo u bazi', () async {
      final before = feedFor(sava);
      server.online = false;
      await before.enqueue(RequestAction.cancel, request('r-2'));
      await pumpEventQueue();
      await before.dispose();

      server.online = true;
      now = now.add(const Duration(minutes: 1));
      final after = feedFor(sava);
      await after.refresh();
      await pumpEventQueue();
      expect(server.statusOf('r-2'), RequestStatus.cancelled);
      expect(await store.pending(sava.id), isEmpty);
    });

    test('istekla prijava: red staje i čeka prijavu istog korisnika, ne briše se', () async {
      final feed = feedFor(sava);
      server.expired = true;
      await feed.enqueue(RequestAction.cancel, request('r-1'));
      await pumpEventQueue();
      expect(await store.pending(sava.id), hasLength(1));
      server.expired = false;
      now = now.add(const Duration(minutes: 10));
      await feed.flush();
      expect(server.statusOf('r-1'), RequestStatus.sent, reason: 'ne šalje dok se korisnik ne prijavi');
      feed.resume();
      await pumpEventQueue();
      expect(server.statusOf('r-1'), RequestStatus.cancelled);
    });

    test('red se ne šalje u ime drugog korisnika koji se prijavio na istom uređaju', () async {
      server.online = false;
      final savas = feedFor(sava);
      await savas.enqueue(RequestAction.cancel, request('r-1'));
      await pumpEventQueue();
      await savas.dispose();

      server
        ..online = true
        ..session = mila;
      final milas = feedFor(mila);
      await milas.refresh();
      await pumpEventQueue();
      expect(server.keys, isEmpty);
      expect((await latest(milas)).pending, isEmpty);
      expect(await store.pending(sava.id), hasLength(1));
    });
  });

  group('sukob i odbijena operacija', () {
    test('pružalac je prihvatio dok je klijent bio bez mreže: operacija izlazi iz reda, stanje sa servera, '
        'razlog ostaje', () async {
      final feed = feedFor(sava);
      await feed.refresh();
      server.online = false;
      await feed.enqueue(RequestAction.cancel, request('r-1'));
      await pumpEventQueue();
      server
        ..change('r-1', RequestStatus.accepted)
        ..online = true;
      final rejections = <RejectedOperation>[];
      final subscription = feed.rejections.listen(rejections.add);
      now = now.add(const Duration(seconds: 5));
      await feed.flush();
      await pumpEventQueue();
      await subscription.cancel();

      final last = await latest(feed);
      expect(last.pending, isEmpty);
      expect(last.requests.firstWhere((r) => r.id.value == 'r-1').status, RequestStatus.accepted);
      expect(last.rejections.single.reason, const StaleRequest(RequestStatus.accepted));
      expect(rejections.single.key, 'k-1');
      expect(server.effects, 0);

      // Ne šalje se ponovo.
      now = now.add(const Duration(minutes: 10));
      await feed.flush();
      expect(server.keys, ['k-1']);

      await feed.acknowledge('k-1');
      expect((await latest(feed)).rejections, isEmpty);
    });

    test('ista namera: moderator je već otkazao, klijentova operacija uspeva bez novog efekta', () async {
      final feed = feedFor(sava);
      await feed.refresh();
      server.online = false;
      await feed.enqueue(RequestAction.cancel, request('r-2'));
      await pumpEventQueue();
      server
        ..change('r-2', RequestStatus.cancelled)
        ..online = true;
      now = now.add(const Duration(seconds: 5));
      await feed.flush();
      final last = await latest(feed);
      expect([last.pending, last.rejections], [isEmpty, isEmpty]);
      expect(server.effects, 0);
    });
  });

  group('akcija samo uz mrežu', () {
    test('uspeh se upisuje u bazu; bez mreže izuzetak i oznaka da veze nema', () async {
      server.session = marko;
      final feed = feedFor(marko);
      await feed.refresh();
      final accepted = await feed.applyNow(RequestAction.accept, request('r-1'));
      expect(accepted.valueOrNull?.status, RequestStatus.accepted);
      expect(store.snapshotOf(marko.id).requests.firstWhere((r) => r.id.value == 'r-1').status, RequestStatus.accepted);
      server.online = false;
      await expectLater(feed.applyNow(RequestAction.accept, request('r-2')), throwsA(isA<RepositoryException>()));
      expect(feed.connection, ServerConnection.offline);
    });
  });
}
