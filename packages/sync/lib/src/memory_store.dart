import 'dart:async';

import 'package:domain/domain.dart';

/// Lokalna baza u memoriji: za testove i za pokretanje bez trajne baze. Ponaša se kao prava (drift):
/// sve po korisniku, tok posle svake promene, odjava briše sve osim reda i nepotvrđenih odbijanja.
final class MemoryRequestsStore implements LocalRequestsStore {
  User? _user;
  final _requests = <UserId, List<CollaborationRequest>>{};
  final _providers = <UserId, List<Provider>>{};
  final _clients = <UserId, List<Client>>{};
  final _refreshedAt = <UserId, DateTime>{};
  final pendingOperations = <PendingOperation>[];
  final rejected = <RejectedOperation>[];
  final _changes = StreamController<void>.broadcast(sync: true);

  void _changed() => _changes.add(null);

  RequestsSnapshot snapshotOf(UserId user) => RequestsSnapshot(
    requests: [...?_requests[user]],
    providers: {for (final p in _providers[user] ?? const <Provider>[]) p.id: p},
    clients: {for (final c in _clients[user] ?? const <Client>[]) c.id: c},
    pending: [
      for (final p in pendingOperations)
        if (p.userId == user) p,
    ],
    rejections: [
      for (final r in rejected)
        if (r.userId == user) r,
    ],
    refreshedAt: _refreshedAt[user],
  );

  @override
  Future<User?> savedUser() async => _user;

  @override
  Future<void> saveUser(User user) async => _user = user;

  @override
  Future<void> forgetUser() async => _user = null;

  @override
  Stream<RequestsSnapshot> watch(UserId user) async* {
    yield snapshotOf(user);
    yield* _changes.stream.map((_) => snapshotOf(user));
  }

  @override
  Future<void> saveRefresh(
    UserId user, {
    required List<CollaborationRequest> requests,
    required List<Provider> providers,
    required List<Client> clients,
    required DateTime refreshedAt,
  }) async {
    _requests[user] = [...requests];
    _providers[user] = [...providers];
    _clients[user] = [...clients];
    _refreshedAt[user] = refreshedAt;
    _changed();
  }

  @override
  Future<void> saveRequest(UserId user, CollaborationRequest request) async {
    final list = _requests[user] ??= [];
    final index = list.indexWhere((r) => r.id == request.id);
    if (index < 0) {
      list.add(request);
    } else {
      list[index] = request;
    }
    _changed();
  }

  @override
  Future<void> enqueue(PendingOperation operation) async {
    pendingOperations.add(operation);
    _changed();
  }

  @override
  Future<List<PendingOperation>> pending(UserId user) async => [
    for (final p in pendingOperations)
      if (p.userId == user) p,
  ];

  @override
  Future<void> updatePending(PendingOperation operation) async {
    final index = pendingOperations.indexWhere((p) => p.key == operation.key);
    if (index >= 0) pendingOperations[index] = operation;
    _changed();
  }

  @override
  Future<void> removePending(String key) async {
    pendingOperations.removeWhere((p) => p.key == key);
    _changed();
  }

  @override
  Future<void> reject(RejectedOperation rejection) async {
    pendingOperations.removeWhere((p) => p.key == rejection.key);
    rejected.add(rejection);
    _changed();
  }

  @override
  Future<void> acknowledge(String key) async {
    rejected.removeWhere((r) => r.key == key);
    _changed();
  }

  @override
  Future<void> clearSession(UserId user) async {
    _requests.remove(user);
    _providers.remove(user);
    _clients.remove(user);
    _refreshedAt.remove(user);
    _changed();
  }
}
