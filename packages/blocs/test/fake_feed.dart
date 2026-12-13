import 'dart:async';

import 'package:domain/domain.dart';

import 'fakes.dart';

/// Lažna lokalna baza za Bloc testove: slika u memoriji nad [FakeRepository] kao serverom. Prava
/// implementacija (drift, red, ponavljanje) je u mobilnoj aplikaciji i ima svoje testove.
final class FakeFeed implements MyRequestsFeed {
  FakeFeed(this.server, this.user);

  final FakeRepository server;
  final User user;
  final _changes = StreamController<RequestsSnapshot>.broadcast();
  var _snapshot = const RequestsSnapshot();
  var _keys = 0;

  @override
  Stream<RequestsSnapshot> watch() async* {
    yield _snapshot;
    yield* _changes.stream;
  }

  void _emit(RequestsSnapshot snapshot) {
    _snapshot = snapshot;
    _changes.add(snapshot);
  }

  RequestsSnapshot _with({
    List<CollaborationRequest>? requests,
    List<PendingOperation>? pending,
    List<RejectedOperation>? rejections,
    DateTime? refreshedAt,
    required ServerConnection connection,
    RepositoryFailure? failure,
  }) => RequestsSnapshot(
    requests: requests ?? _snapshot.requests,
    providers: _snapshot.providers,
    clients: _snapshot.clients,
    pending: pending ?? _snapshot.pending,
    rejections: rejections ?? _snapshot.rejections,
    refreshedAt: refreshedAt ?? _snapshot.refreshedAt,
    connection: connection,
    refreshFailure: failure,
  );

  @override
  Future<void> refresh() async {
    try {
      final page = await server.requests(limit: 200);
      final catalog = await server.catalog();
      final clients = AccessPolicy.canViewClients(user) ? await server.allClients() : const <Client>[];
      _emit(
        RequestsSnapshot(
          requests: page.items,
          providers: {for (final entry in catalog) entry.provider.id: entry.provider},
          clients: {for (final c in clients) c.id: c},
          pending: _snapshot.pending,
          rejections: _snapshot.rejections,
          refreshedAt: createdAt,
          connection: ServerConnection.online,
        ),
      );
    } on RepositoryException catch (error) {
      _emit(_with(connection: ServerConnection.offline, failure: error.failure));
    }
  }

  @override
  Future<void> enqueue(RequestAction action, CollaborationRequest request) async {
    final operation = PendingOperation(
      key: 'k-${++_keys}',
      userId: user.id,
      requestId: request.id,
      action: action,
      seen: request.status,
      recordedAt: createdAt,
    );
    _emit(_with(pending: [..._snapshot.pending, operation], connection: _snapshot.connection));
    final Result<CollaborationRequest> result;
    try {
      result = await server.apply(action, request.id, from: request.status, idempotencyKey: operation.key);
    } on RepositoryException {
      _emit(_with(connection: ServerConnection.offline, failure: _snapshot.refreshFailure));
      return;
    }
    final pending = [..._snapshot.pending]..remove(operation);
    switch (result) {
      case Success(:final value):
        _emit(_with(requests: _replace(value), pending: pending, connection: ServerConnection.online));
      case Failure(:final error):
        final rejection = RejectedOperation(
          key: operation.key,
          userId: user.id,
          requestId: request.id,
          action: action,
          reason: error,
          recordedAt: createdAt,
          rejectedAt: createdAt,
        );
        _emit(
          _with(pending: pending, rejections: [..._snapshot.rejections, rejection], connection: _snapshot.connection),
        );
        await refresh();
    }
  }

  @override
  Future<Result<CollaborationRequest>> applyNow(RequestAction action, CollaborationRequest request) async {
    final Result<CollaborationRequest> result;
    try {
      result = await server.apply(action, request.id, from: request.status);
    } on RepositoryException {
      _emit(_with(connection: ServerConnection.offline, failure: _snapshot.refreshFailure));
      rethrow;
    }
    if (result case Success(:final value)) {
      _emit(_with(requests: _replace(value), connection: ServerConnection.online));
    } else {
      await refresh();
    }
    return result;
  }

  @override
  Future<void> acknowledge(String key) async => _emit(
    _with(
      rejections: [
        for (final r in _snapshot.rejections)
          if (r.key != key) r,
      ],
      connection: _snapshot.connection,
      failure: _snapshot.refreshFailure,
    ),
  );

  List<CollaborationRequest> _replace(CollaborationRequest value) => [
    for (final r in _snapshot.requests) r.id == value.id ? value : r,
  ];

  Future<void> dispose() => _changes.close();
}
