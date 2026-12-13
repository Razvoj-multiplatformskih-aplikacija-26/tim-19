import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:clock/clock.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';

import 'local/local_database.dart';

/// Koliko zahteva osvežavanje čuva na uređaju; server ne vraća više od 200 po strani.
const keptOnDevice = 200;

/// Zahtevi prijavljenog korisnika, prvo iz lokalne baze (port [MyRequestsFeed] iz domena).
///
/// - **Izvor podataka je baza.** [watch] čita samo [database]; [refresh] upisuje odgovor servera u bazu, pa
///   ekran promenu dobija iz toka. Kada osvežavanje ne uspe, poslednji podaci ostaju, uz razlog.
/// - **Red operacija.** [enqueue] upisuje operaciju u tabelu `pending_operations`, sa ključem napravljenim
///   tada, i odmah pokušava da je pošalje. Ključ ide uz svaki pokušaj, pa server operaciju primenjuje jednom.
/// - **Ponavljanje** ([retriesAfter], [retryEvery] iz domena): dok ima neposlatih operacija ili server nije
///   dostupan, na svakih 10 s osvežavanje i slanje reda. Istekla prijava zaustavlja red do nove prijave.
/// - **Odbijena operacija** prelazi u tabelu `rejected_operations` (vidi se i posle gašenja), javlja se na
///   [rejections] (sistemsko obaveštenje), a lokalno stanje se vraća na stanje sa servera.
/// - Sve je u ime [user]: red se nikad ne šalje u ime drugog korisnika.
final class LocalFirstRequests implements MyRequestsFeed {
  LocalFirstRequests({
    required this.database,
    required this.requests,
    required this.providers,
    required this.user,
    this.clients,
    String Function()? newKey,
  }) : _newKey = newKey ?? randomKey;

  final LocalDatabase database;
  final RequestsRepository requests;
  final ProvidersRepository providers;

  /// Imena klijenata; samo pružalac ih vidi.
  final ClientsRepository? clients;
  final User user;
  final String Function() _newKey;

  var _connection = ServerConnection.unknown;
  RepositoryFailure? _refreshFailure;
  final _statusChanged = StreamController<void>.broadcast();
  final _rejections = StreamController<RejectedOperation>.broadcast();
  Timer? _timer;
  Future<void>? _sending;
  var _sendAgain = false;
  var _waitingForSignIn = false;
  var _disposed = false;

  String get _id => user.id.value;

  /// Operacije koje je server upravo odbio; aplikacija od njih pravi sistemsko obaveštenje.
  Stream<RejectedOperation> get rejections => _rejections.stream;

  ServerConnection get connection => _connection;

  @override
  Stream<RequestsSnapshot> watch() {
    // Svaka promena u bazi ili u stanju veze daje novu sliku za ekran.
    final changes = StreamController<void>();
    StreamSubscription<void>? tables;
    StreamSubscription<void>? status;
    changes
      ..onListen = () {
        tables = database
            .tableUpdates(
              TableUpdateQuery.onAllTables([
                database.cachedRequests,
                database.cachedProviders,
                database.cachedClients,
                database.refreshes,
                database.pendingOperations,
                database.rejectedOperations,
              ]),
            )
            .listen((_) => changes.add(null));
        status = _statusChanged.stream.listen(changes.add);
        changes.add(null);
      }
      ..onCancel = () async {
        await tables?.cancel();
        await status?.cancel();
      };
    return changes.stream.asyncMap((_) => _snapshot());
  }

  @override
  Future<void> refresh() async {
    if (await _pull()) {
      await send();
    } else {
      _scheduleRetry();
    }
  }

  @override
  Future<void> enqueue(RequestAction action, CollaborationRequest request) async {
    await database
        .into(database.pendingOperations)
        .insert(
          PendingOperationsCompanion.insert(
            key: _newKey(),
            userId: _id,
            requestId: request.id.value,
            action: action.name,
            seen: request.status.name,
            recordedAt: clock.now().toUtc(),
          ),
        );
    // Slanje koje je već u toku pročitalo je red pre ove operacije: posle njega još jedan krug.
    _sendAgain = _sending != null;
    unawaited(send());
  }

  @override
  Future<Result<CollaborationRequest>> applyNow(RequestAction action, CollaborationRequest request) async {
    final Result<CollaborationRequest> result;
    try {
      result = await requests.apply(action, request.id, from: request.status);
    } on RepositoryException catch (error) {
      _failed(error.failure);
      rethrow;
    }
    _reached();
    switch (result) {
      case Success(:final value):
        await _saveRequest(value);
      case Failure():
        // Neko je promenio zahtev u međuvremenu: sveži podaci sa servera.
        await _pull();
    }
    return result;
  }

  @override
  Future<void> acknowledge(String key) =>
      (database.delete(database.rejectedOperations)..where((r) => r.key.equals(key))).go();

  /// Šalje red, najstarije operacije prve. Pokreće se samo: posle upisa, pri osvežavanju i po tajmeru.
  /// Poziv dok slanje traje čeka to isto slanje.
  Future<void> send() {
    if (_disposed || _waitingForSignIn) return Future.value();
    return _sending ??= _sendAll().whenComplete(() => _sending = null);
  }

  Future<void> _sendAll() async {
    do {
      _sendAgain = false;
      await _sendQueue();
    } while (_sendAgain && !_disposed && !_waitingForSignIn);
    _scheduleRetry();
  }

  Future<void> _sendQueue() async {
    var restore = false;
    for (final operation in await _pending()) {
      if (_disposed) return;
      final Result<CollaborationRequest> result;
      try {
        result = await requests.apply(
          operation.action,
          operation.requestId,
          from: operation.seen,
          idempotencyKey: operation.key,
        );
      } on RepositoryException catch (error) {
        // Operacija ostaje u redu. Istekla prijava čeka da se isti korisnik ponovo prijavi.
        if (!retriesAfter(error.failure)) _waitingForSignIn = true;
        _failed(error.failure);
        break;
      }
      _reached();
      switch (result) {
        case Success(:final value):
          await database.transaction(() async {
            await _saveRequest(value);
            await _removePending(operation.key);
          });
        case Failure(:final error):
          final rejection = RejectedOperation(
            key: operation.key,
            userId: operation.userId,
            requestId: operation.requestId,
            action: operation.action,
            reason: error,
            recordedAt: operation.recordedAt,
            rejectedAt: clock.now().toUtc(),
          );
          await _reject(rejection);
          _rejections.add(rejection);
          restore = true;
      }
    }
    // Lokalno stanje se vraća na stanje sa servera.
    if (restore) await _pull();
  }

  /// Prijava je istekla, a korisnik se ponovo prijavio: red može dalje.
  void resume() {
    _waitingForSignIn = false;
    unawaited(send());
  }

  /// Gasi tajmer; feed pripada jednoj prijavi.
  Future<void> dispose() async {
    _disposed = true;
    _timer?.cancel();
    await _statusChanged.close();
    await _rejections.close();
  }

  /// Osvežavanje sa servera u bazu. Vraća da li je uspelo; neuspeh ostaje u stanju, ne baca se.
  Future<bool> _pull() async {
    final List<CollaborationRequest> items;
    final List<Provider> names;
    final List<Client> clientNames;
    try {
      items = (await requests.requests(limit: keptOnDevice)).items;
      names = [for (final entry in await providers.catalog()) entry.provider];
      clientNames = switch (clients) {
        final clients? when AccessPolicy.canViewClients(user) => await clients.allClients(),
        _ => const <Client>[],
      };
    } on RepositoryException catch (error) {
      _failed(error.failure, refreshing: true);
      return false;
    }
    await _saveRefresh(items, names, clientNames);
    _reached(refreshed: true);
    return true;
  }

  void _reached({bool refreshed = false}) => _setStatus(ServerConnection.online, refreshed ? null : _refreshFailure);

  void _failed(RepositoryFailure failure, {bool refreshing = false}) {
    // Server koji odgovori greškom je dostupan; nedostupan je samo kada odgovora nema.
    final connection = failure == RepositoryFailure.unreachable ? ServerConnection.offline : ServerConnection.online;
    _setStatus(connection, refreshing ? failure : _refreshFailure ?? failure);
  }

  void _setStatus(ServerConnection connection, RepositoryFailure? failure) {
    if (_disposed) return;
    final changed = connection != _connection || failure != _refreshFailure;
    _connection = connection;
    _refreshFailure = failure;
    if (changed) _statusChanged.add(null);
  }

  /// Dok ima neposlatih operacija ili server nije dostupan: sledeći pokušaj za [retryEvery].
  void _scheduleRetry() {
    _timer?.cancel();
    if (_disposed || _waitingForSignIn) return;
    unawaited(
      _pending().then((waiting) {
        if (_disposed || (waiting.isEmpty && _connection != ServerConnection.offline)) return;
        _timer = Timer(retryEvery, () => unawaited(refresh()));
      }),
    );
  }

  // --- Lokalna baza ---

  Future<RequestsSnapshot> _snapshot() async {
    final requests = await (database.select(database.cachedRequests)..where((r) => r.userId.equals(_id))).get();
    final providers = await (database.select(database.cachedProviders)..where((p) => p.userId.equals(_id))).get();
    final clients = await (database.select(database.cachedClients)..where((c) => c.userId.equals(_id))).get();
    final refreshed = await (database.select(database.refreshes)..where((r) => r.userId.equals(_id))).getSingleOrNull();
    final rejected =
        await (database.select(database.rejectedOperations)
              ..where((r) => r.userId.equals(_id))
              ..orderBy([(r) => OrderingTerm.asc(r.rejectedAt)]))
            .get();
    return RequestsSnapshot(
      requests: [for (final r in requests) _request(r)],
      providers: {for (final p in providers) ProviderId(p.id): _provider(p)},
      clients: {for (final c in clients) ClientId(c.id): Client(id: ClientId(c.id), name: c.name)},
      pending: await _pending(),
      rejections: [for (final r in rejected) _rejection(r)],
      refreshedAt: refreshed?.refreshedAt.toUtc(),
      connection: _connection,
      refreshFailure: _refreshFailure,
    );
  }

  /// Red prijavljenog korisnika, najstarije operacije prve; tuđe operacije se ne čitaju.
  Future<List<PendingOperation>> _pending() async {
    final rows =
        await (database.select(database.pendingOperations)
              ..where((p) => p.userId.equals(_id))
              ..orderBy([(p) => OrderingTerm.asc(p.recordedAt)]))
            .get();
    return [
      for (final p in rows)
        PendingOperation(
          key: p.key,
          userId: UserId(p.userId),
          requestId: RequestId(p.requestId),
          action: RequestAction.values.byName(p.action),
          seen: RequestStatus.values.byName(p.seen),
          recordedAt: p.recordedAt.toUtc(),
        ),
    ];
  }

  Future<void> _saveRefresh(List<CollaborationRequest> requests, List<Provider> providers, List<Client> clients) =>
      database.transaction(() async {
        await database.clearSession(user.id);
        await database.batch((batch) {
          batch
            ..insertAll(database.cachedRequests, [for (final r in requests) _requestRow(r)])
            ..insertAll(database.cachedProviders, [
              for (final p in providers)
                CachedProvidersCompanion.insert(
                  userId: _id,
                  id: p.id.value,
                  name: p.name,
                  verified: p.verified,
                  genres: p.genres.map((g) => g.name).join(','),
                  services: p.services.map((s) => s.name).join(','),
                  priceFrom: p.priceFrom,
                  capacity: p.capacity,
                  bio: p.bio,
                ),
            ])
            ..insertAll(database.cachedClients, [
              for (final c in clients) CachedClientsCompanion.insert(userId: _id, id: c.id.value, name: c.name),
            ])
            ..insert(database.refreshes, RefreshesCompanion.insert(userId: _id, refreshedAt: clock.now().toUtc()));
        });
      });

  Future<void> _saveRequest(CollaborationRequest request) =>
      database.into(database.cachedRequests).insertOnConflictUpdate(_requestRow(request));

  Future<void> _removePending(String key) =>
      (database.delete(database.pendingOperations)..where((p) => p.key.equals(key))).go();

  Future<void> _reject(RejectedOperation rejection) => database.transaction(() async {
    await _removePending(rejection.key);
    await database
        .into(database.rejectedOperations)
        .insertOnConflictUpdate(
          RejectedOperationsCompanion.insert(
            key: rejection.key,
            userId: rejection.userId.value,
            requestId: rejection.requestId.value,
            action: rejection.action.name,
            reason: jsonEncode(rejection.reason.toProblem().toJson()),
            recordedAt: rejection.recordedAt,
            rejectedAt: rejection.rejectedAt,
          ),
        );
  });

  CachedRequestsCompanion _requestRow(CollaborationRequest r) => CachedRequestsCompanion.insert(
    userId: _id,
    id: r.id.value,
    clientId: r.clientId.value,
    providerId: r.providerId.value,
    service: r.service.name,
    note: r.note,
    status: r.status.name,
    revisions: r.revisions,
    createdAt: r.createdAt,
  );

  CollaborationRequest _request(CachedRequest r) => CollaborationRequest(
    id: RequestId(r.id),
    clientId: ClientId(r.clientId),
    providerId: ProviderId(r.providerId),
    service: ServiceType.values.byName(r.service),
    note: r.note,
    status: RequestStatus.values.byName(r.status),
    createdAt: r.createdAt.toUtc(),
    revisions: r.revisions,
  );

  Provider _provider(CachedProvider p) => Provider(
    id: ProviderId(p.id),
    name: p.name,
    verified: p.verified,
    genres: [
      for (final g in p.genres.split(','))
        if (g.isNotEmpty) Genre.values.byName(g),
    ],
    services: [
      for (final s in p.services.split(','))
        if (s.isNotEmpty) ServiceType.values.byName(s),
    ],
    priceFrom: p.priceFrom,
    capacity: p.capacity,
    bio: p.bio,
  );

  RejectedOperation _rejection(RejectedOperationRow r) => RejectedOperation(
    key: r.key,
    userId: UserId(r.userId),
    requestId: RequestId(r.requestId),
    action: RequestAction.values.byName(r.action),
    reason: ProblemDto.fromJson(jsonDecode(r.reason) as Map<String, Object?>).toDomainError(),
    recordedAt: r.recordedAt.toUtc(),
    rejectedAt: r.rejectedAt.toUtc(),
  );
}

final _random = Random.secure();

/// Ključ operacije: 128 nasumičnih bitova, heksadecimalno. Pravi se na uređaju kada operacija uđe u red.
String randomKey() => [for (var i = 0; i < 16; i++) _random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
