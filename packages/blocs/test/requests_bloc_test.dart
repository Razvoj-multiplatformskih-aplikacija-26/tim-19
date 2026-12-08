import 'package:bloc_test/bloc_test.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:sync/sync.dart';
import 'package:test/test.dart';

import 'fakes.dart';

void main() {
  late FakeRepository repo;
  late MemoryRequestsStore store;
  final feeds = <LocalFirstRequests>[];

  LocalFirstRequests feedFor(User user) {
    final feed = LocalFirstRequests(
      store: store,
      requests: repo,
      providers: repo,
      clients: repo,
      user: user,
      probeEvery: const Duration(hours: 1),
    );
    feeds.add(feed);
    return feed;
  }

  RequestsBloc build([User user = anaUser]) => RequestsBloc(feed: feedFor(user), user: user);

  Future<RequestsLoaded> loaded(RequestsBloc bloc) async {
    bloc.add(const LoadRequests());
    return await bloc.stream.firstWhere((s) => s is RequestsLoaded) as RequestsLoaded;
  }

  Future<RequestsLoaded> settled(RequestsBloc bloc) async {
    await pumpEventQueue();
    return bloc.state as RequestsLoaded;
  }

  setUp(() {
    repo = FakeRepository(
      requests: [
        request('r-1', RequestStatus.sent),
        request('r-2', RequestStatus.accepted, minutes: 5),
        request('r-3', RequestStatus.sent, client: boris),
      ],
    );
    store = MemoryRequestsStore();
  });

  tearDown(() async {
    for (final feed in feeds) {
      await feed.dispose();
    }
    feeds.clear();
  });

  blocTest<RequestsBloc, RequestsState>(
    'iz lokalne baze: samo zahtevi prijavljenog klijenta, najnoviji prvi, sa vremenom osvežavanja',
    build: build,
    act: (bloc) => bloc.add(const LoadRequests()),
    wait: Duration.zero,
    verify: (bloc) {
      final state = bloc.state as RequestsLoaded;
      expect(state.items.map((r) => r.id.value), ['r-2', 'r-1']);
      expect(state.connection, ServerConnection.online);
      expect(state.refreshedAt, isNotNull);
    },
  );

  blocTest<RequestsBloc, RequestsState>(
    'prazna lista je prazno stanje, ne greška',
    setUp: () => repo.stored.clear(),
    build: build,
    act: (bloc) => bloc.add(const LoadRequests()),
    wait: Duration.zero,
    verify: (bloc) => expect((bloc.state as RequestsLoaded).items, isEmpty),
  );

  blocTest<RequestsBloc, RequestsState>(
    'prvo pokretanje bez mreže: greška sa razlogom, pa „Pokušaj ponovo“ učitava',
    setUp: () => repo.failNext = 1,
    build: build,
    act: (bloc) async {
      bloc.add(const LoadRequests());
      await pumpEventQueue();
      bloc.add(const RetryLoad());
    },
    wait: Duration.zero,
    expect: () => [isA<RequestsError>(), const RequestsLoading(), isA<RequestsLoaded>(), isA<RequestsLoaded>()],
  );

  test('osvežavanje bez mreže ostavlja poslednje podatke, uz razlog i stanje veze', () async {
    final bloc = build();
    await loaded(bloc);
    repo.failNext = 1;
    bloc.add(const LoadRequests());
    final state = await settled(bloc);
    expect(state.items, hasLength(2));
    expect([state.connection, state.refreshFailure], [ServerConnection.offline, RepositoryFailure.unreachable]);
    await bloc.close();
  });

  test('otkazivanje ide u red: odmah se vidi kao otkazano, uz oznaku da čeka slanje', () async {
    final bloc = build();
    await loaded(bloc);
    repo.failNext = 1;
    bloc.add(const CancelRequest(RequestId('r-1')));
    final state = await settled(bloc);
    expect(state.byId(const RequestId('r-1'))?.status, RequestStatus.cancelled);
    expect(state.isPending(const RequestId('r-1')), isTrue);
    expect(state.actionsFor(state.byId(const RequestId('r-1'))!), isEmpty);
    expect(state.notice, const RequestActionQueued(RequestAction.cancel, RequestId('r-1')));
    expect(repo.stored.first.status, RequestStatus.sent);
    await bloc.close();
  });

  test('otkazivanje uz mrežu stiže na server i ne čeka više', () async {
    final bloc = build();
    await loaded(bloc);
    bloc.add(const CancelRequest(RequestId('r-1')));
    final state = await settled(bloc);
    expect(repo.stored.first.status, RequestStatus.cancelled);
    expect(state.isPending(const RequestId('r-1')), isFalse);
    expect(state.byId(const RequestId('r-1'))?.status, RequestStatus.cancelled);
    await bloc.close();
  });

  test('server odbije otkazivanje (pružalac je prihvatio): stanje sa servera i odbijanje sa razlogom', () async {
    final bloc = build();
    await loaded(bloc);
    repo.stored[0] = repo.stored[0].copyWith(status: RequestStatus.accepted);
    bloc.add(const CancelRequest(RequestId('r-1')));
    var state = await settled(bloc);
    expect(state.byId(const RequestId('r-1'))?.status, RequestStatus.accepted);
    expect(state.rejections.single.reason, const StaleRequest(RequestStatus.accepted));
    expect(state.rejectionsFor(const RequestId('r-1')), hasLength(1));
    bloc.add(RejectionAcknowledged(state.rejections.single.key));
    state = await settled(bloc);
    expect(state.rejections, isEmpty);
    await bloc.close();
  });

  blocTest<RequestsBloc, RequestsState>(
    'pravilo iz domena odbija otkazivanje prihvaćenog zahteva, bez reda',
    build: build,
    act: (bloc) async {
      await loaded(bloc);
      bloc.add(const CancelRequest(RequestId('r-2')));
    },
    wait: Duration.zero,
    verify: (bloc) {
      final state = bloc.state as RequestsLoaded;
      expect(state.notice, const RequestActionRejected(RequestAction.cancel, CancelNotAllowed(RequestStatus.accepted)));
      expect(state.pending, isEmpty);
    },
  );

  group('pružalac u mobilnoj', () {
    const markoUser = User(id: UserId('p-marko'), name: 'Marko', role: Role.provider);

    test('vidi zahteve upućene njemu, imena klijenata i samo prihvatanje i odbijanje poslatih', () async {
      repo = FakeRepository(requests: repo.stored, session: markoUser);
      final bloc = build(markoUser);
      final state = await loaded(bloc);
      expect(state.items, hasLength(3));
      expect(state.actionsFor(state.byId(const RequestId('r-1'))!), [RequestAction.accept, RequestAction.reject]);
      expect(state.actionsFor(state.byId(const RequestId('r-2'))!), isEmpty);
      expect(state.clientName(state.byId(const RequestId('r-3'))!), 'Boris');
      await bloc.close();
    });

    test('prihvatanje radi samo uz mrežu: uspeh u bazi, bez mreže obaveštenje o grešci', () async {
      repo = FakeRepository(requests: repo.stored, session: markoUser);
      final bloc = build(markoUser);
      await loaded(bloc);
      bloc.add(const RequestActionRequested(RequestAction.accept, RequestId('r-1')));
      var state = await settled(bloc);
      expect(state.byId(const RequestId('r-1'))?.status, RequestStatus.accepted);
      expect(state.notice, isA<RequestActionDone>());
      repo.failNext = 1;
      bloc.add(const RequestActionRequested(RequestAction.accept, RequestId('r-3')));
      state = await settled(bloc);
      expect(state.notice, isA<RequestActionFailed>());
      expect([state.isBusy, state.connection], [false, ServerConnection.offline]);
      await bloc.close();
    });
  });
}
