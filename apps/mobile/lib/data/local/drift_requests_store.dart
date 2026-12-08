import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';

import 'local_database.dart';

/// Lokalna baza iza porta [LocalRequestsStore] (domen), na SQLite-u preko drift-a. Logika reda i
/// ponavljanja je u `packages/sync`; ovde je samo čuvanje i čitanje.
final class DriftRequestsStore implements LocalRequestsStore {
  DriftRequestsStore(this._db);

  final LocalDatabase _db;

  @override
  Future<User?> savedUser() async {
    final row = await _db.select(_db.savedUsers).getSingleOrNull();
    if (row == null) return null;
    return User(id: UserId(row.id), name: row.name, role: Role.values.byName(row.role));
  }

  @override
  Future<void> saveUser(User user) => _db
      .into(_db.savedUsers)
      .insertOnConflictUpdate(SavedUsersCompanion.insert(id: user.id.value, name: user.name, role: user.role.name));

  @override
  Future<void> forgetUser() => _db.delete(_db.savedUsers).go();

  @override
  Stream<RequestsSnapshot> watch(UserId user) async* {
    yield await _snapshot(user);
    final changes = _db.tableUpdates(
      TableUpdateQuery.onAllTables([
        _db.cachedRequests,
        _db.cachedProviders,
        _db.cachedClients,
        _db.refreshes,
        _db.pendingOperations,
        _db.rejectedOperations,
      ]),
    );
    yield* changes.asyncMap((_) => _snapshot(user));
  }

  Future<RequestsSnapshot> _snapshot(UserId user) async {
    final id = user.value;
    final requests = await (_db.select(_db.cachedRequests)..where((r) => r.userId.equals(id))).get();
    final providers = await (_db.select(_db.cachedProviders)..where((p) => p.userId.equals(id))).get();
    final clients = await (_db.select(_db.cachedClients)..where((c) => c.userId.equals(id))).get();
    final refreshed = await (_db.select(_db.refreshes)..where((r) => r.userId.equals(id))).getSingleOrNull();
    final pending = await pendingOf(id);
    final rejected =
        await (_db.select(_db.rejectedOperations)
              ..where((r) => r.userId.equals(id))
              ..orderBy([(r) => OrderingTerm.asc(r.rejectedAt)]))
            .get();
    return RequestsSnapshot(
      requests: [for (final r in requests) _request(r)],
      providers: {for (final p in providers) ProviderId(p.id): _provider(p)},
      clients: {for (final c in clients) ClientId(c.id): Client(id: ClientId(c.id), name: c.name)},
      pending: pending,
      rejections: [for (final r in rejected) _rejection(r)],
      refreshedAt: refreshed?.refreshedAt.toUtc(),
    );
  }

  @override
  Future<void> saveRefresh(
    UserId user, {
    required List<CollaborationRequest> requests,
    required List<Provider> providers,
    required List<Client> clients,
    required DateTime refreshedAt,
  }) => _db.transaction(() async {
    final id = user.value;
    await (_db.delete(_db.cachedRequests)..where((r) => r.userId.equals(id))).go();
    await (_db.delete(_db.cachedProviders)..where((p) => p.userId.equals(id))).go();
    await (_db.delete(_db.cachedClients)..where((c) => c.userId.equals(id))).go();
    await _db.batch((batch) {
      batch
        ..insertAll(_db.cachedRequests, [for (final r in requests) _requestRow(id, r)])
        ..insertAll(_db.cachedProviders, [
          for (final p in providers)
            CachedProvidersCompanion.insert(
              userId: id,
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
        ..insertAll(_db.cachedClients, [
          for (final c in clients) CachedClientsCompanion.insert(userId: id, id: c.id.value, name: c.name),
        ])
        ..insert(
          _db.refreshes,
          RefreshesCompanion.insert(userId: id, refreshedAt: refreshedAt),
          mode: InsertMode.insertOrReplace,
        );
    });
  });

  @override
  Future<void> saveRequest(UserId user, CollaborationRequest request) =>
      _db.into(_db.cachedRequests).insertOnConflictUpdate(_requestRow(user.value, request));

  @override
  Future<void> enqueue(PendingOperation operation) => _db
      .into(_db.pendingOperations)
      .insert(
        PendingOperationsCompanion.insert(
          key: operation.key,
          userId: operation.userId.value,
          requestId: operation.requestId.value,
          action: operation.action.name,
          seen: operation.seen.name,
          recordedAt: operation.recordedAt,
        ),
      );

  @override
  Future<List<PendingOperation>> pending(UserId user) => pendingOf(user.value);

  Future<List<PendingOperation>> pendingOf(String user) async {
    final rows =
        await (_db.select(_db.pendingOperations)
              ..where((p) => p.userId.equals(user))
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
          attempts: p.attempts,
          nextAttemptAt: p.nextAttemptAt?.toUtc(),
          lastFailure: switch (p.lastFailure) {
            final name? => RepositoryFailure.values.byName(name),
            null => null,
          },
        ),
    ];
  }

  @override
  Future<void> updatePending(PendingOperation operation) =>
      (_db.update(_db.pendingOperations)..where((p) => p.key.equals(operation.key))).write(
        PendingOperationsCompanion(
          attempts: Value(operation.attempts),
          nextAttemptAt: Value(operation.nextAttemptAt),
          lastFailure: Value(operation.lastFailure?.name),
        ),
      );

  @override
  Future<void> removePending(String key) => (_db.delete(_db.pendingOperations)..where((p) => p.key.equals(key))).go();

  @override
  Future<void> reject(RejectedOperation rejection) => _db.transaction(() async {
    await removePending(rejection.key);
    await _db
        .into(_db.rejectedOperations)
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

  @override
  Future<void> acknowledge(String key) => (_db.delete(_db.rejectedOperations)..where((r) => r.key.equals(key))).go();

  @override
  Future<void> clearSession(UserId user) => _db.transaction(() async {
    final id = user.value;
    await (_db.delete(_db.cachedRequests)..where((r) => r.userId.equals(id))).go();
    await (_db.delete(_db.cachedProviders)..where((p) => p.userId.equals(id))).go();
    await (_db.delete(_db.cachedClients)..where((c) => c.userId.equals(id))).go();
    await (_db.delete(_db.refreshes)..where((r) => r.userId.equals(id))).go();
  });

  CachedRequestsCompanion _requestRow(String user, CollaborationRequest r) => CachedRequestsCompanion.insert(
    userId: user,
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
