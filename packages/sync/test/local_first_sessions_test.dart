import 'package:domain/domain.dart';
import 'package:sync/sync.dart';
import 'package:test/test.dart';

import 'fakes.dart';

void main() {
  late FakeSessions remote;
  late MemoryRequestsStore store;
  late LocalFirstSessions sessions;

  PendingOperation cancellation(User user) => PendingOperation(
    key: 'k-${user.id.value}',
    userId: user.id,
    requestId: const RequestId('r-1'),
    action: RequestAction.cancel,
    seen: RequestStatus.sent,
    recordedAt: createdAt,
  );

  setUp(() async {
    remote = FakeSessions();
    store = MemoryRequestsStore();
    sessions = LocalFirstSessions(remote: remote, store: store);
    await sessions.signIn(username: 'klijent1', password: 'x', app: ClientApp.mobile);
    await store.saveRefresh(
      sava.id,
      requests: [request('r-1')],
      providers: const [],
      clients: const [],
      refreshedAt: createdAt,
    );
  });

  test('pokretanje bez mreže otvara aplikaciju sa korisnikom poslednje prijave', () async {
    remote.online = false;
    expect(await sessions.current(), sava);
  });

  test('server kaže da prijave nema: podaci te prijave se brišu', () async {
    remote.user = null;
    expect(await sessions.current(), isNull);
    expect(await store.savedUser(), isNull);
    expect(store.snapshotOf(sava.id).hasData, isFalse);
  });

  test('odjava bez mreže briše podatke prijave, a neposlate operacije ostaju za istog korisnika', () async {
    await store.enqueue(cancellation(sava));
    remote.online = false;
    await sessions.signOut();
    final left = store.snapshotOf(sava.id);
    expect([left.hasData, left.requests], [false, isEmpty]);
    expect(left.pending.single.key, 'k-c-sava');
    expect(await store.savedUser(), isNull);
    expect(remote.signOuts, 1);
  });

  test('drugi korisnik na istom uređaju ne vidi podatke ni red prethodnog', () async {
    await store.enqueue(cancellation(sava));
    await sessions.signIn(username: 'klijent2', password: 'x', app: ClientApp.mobile);
    expect(await store.savedUser(), mila);
    expect(store.snapshotOf(sava.id).hasData, isFalse);
    final milas = store.snapshotOf(mila.id);
    expect([milas.requests, milas.pending], [isEmpty, isEmpty]);
    expect(store.snapshotOf(sava.id).pending, hasLength(1));
  });
}
