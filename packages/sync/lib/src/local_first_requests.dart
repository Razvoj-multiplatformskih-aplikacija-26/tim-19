import 'dart:async';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:domain/domain.dart';

/// Koliko zahteva osvežavanje čuva na uređaju; server ne vraća više od 200 po strani.
const keptOnDevice = 200;

/// Zahtevi prijavljenog korisnika, prvo iz lokalne baze.
///
/// - **Izvor podataka je baza.** [watch] čita samo [store]; [refresh] upisuje odgovor servera u bazu, pa
///   ekran promenu dobija iz toka. Kada osvežavanje ne uspe, poslednji podaci ostaju, uz razlog.
/// - **Red operacija.** [enqueue] upisuje operaciju u trajni red u bazi, sa ključem napravljenim tada, i
///   pokušava da je pošalje. Red se šalje sam: pri pokretanju (prvo osvežavanje), kada se veza vrati, po
///   tajmeru i posle svake nove operacije. Ključ ide uz svaki pokušaj, pa server operaciju primenjuje jednom.
/// - **Pravilo ponavljanja** je [RetryPolicy] iz domena: nema veze i greška servera se ponavljaju sa rastućim
///   razmakom, istekla prijava čeka prijavu istog korisnika, odbijanje izlazi iz reda.
/// - **Odbijena operacija** postaje [RejectedOperation] u bazi (vidi se i posle gašenja), javlja se na
///   [rejections] (sistemsko obaveštenje), a lokalno stanje se vraća na stanje sa servera.
/// - Sve je u ime [user]: red se nikad ne šalje u ime drugog korisnika.
final class LocalFirstRequests implements MyRequestsFeed {
  LocalFirstRequests({
    required this.store,
    required this.requests,
    required this.providers,
    required this.user,
    this.clients,
    this.policy = retryPolicy,
    this.probeEvery = const Duration(seconds: 10),
    DateTime Function()? now,
    String Function()? newKey,
  }) : _now = now ?? (() => clock.now().toUtc()),
       _newKey = newKey ?? randomKey;

  final LocalRequestsStore store;
  final RequestsRepository requests;
  final ProvidersRepository providers;

  /// Imena klijenata; samo pružalac ih vidi.
  final ClientsRepository? clients;
  final User user;
  final RetryPolicy policy;

  /// Dok server nije dostupan, ovoliko često se proverava da li se veza vratila.
  final Duration probeEvery;

  final DateTime Function() _now;
  final String Function() _newKey;

  var _connection = ServerConnection.unknown;
  RepositoryFailure? _refreshFailure;
  final _statusChanged = StreamController<void>.broadcast();
  final _rejections = StreamController<RejectedOperation>.broadcast();
  Timer? _retryTimer;
  Timer? _probeTimer;
  var _flushing = false;
  var _flushAgain = false;
  var _waitingForSignIn = false;
  var _disposed = false;

  /// Operacije koje je server upravo odbio; aplikacija od njih pravi sistemsko obaveštenje.
  Stream<RejectedOperation> get rejections => _rejections.stream;

  ServerConnection get connection => _connection;

  @override
  Stream<RequestsSnapshot> watch() {
    RequestsSnapshot? stored;
    late final StreamController<RequestsSnapshot> controller;
    StreamSubscription<RequestsSnapshot>? fromStore;
    StreamSubscription<void>? fromStatus;
    void push() {
      if (stored case final snapshot?) {
        controller.add(
          snapshot.copyWith(
            connection: _connection,
            refreshFailure: _refreshFailure,
            clearFailure: _refreshFailure == null,
          ),
        );
      }
    }

    controller = StreamController<RequestsSnapshot>(
      onListen: () {
        fromStore = store.watch(user.id).listen((snapshot) {
          stored = snapshot;
          push();
        }, onError: controller.addError);
        fromStatus = _statusChanged.stream.listen((_) => push());
      },
      onCancel: () async {
        await fromStore?.cancel();
        await fromStatus?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> refresh() async {
    if (await _pull()) unawaited(flush());
  }

  @override
  Future<void> enqueue(RequestAction action, CollaborationRequest request) async {
    await store.enqueue(
      PendingOperation(
        key: _newKey(),
        userId: user.id,
        requestId: request.id,
        action: action,
        seen: request.status,
        recordedAt: _now(),
      ),
    );
    unawaited(flush());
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
        await store.saveRequest(user.id, value);
      case Failure():
        // Neko je promenio zahtev u međuvremenu: sveži podaci sa servera.
        await _pull();
    }
    return result;
  }

  @override
  Future<void> acknowledge(String key) => store.acknowledge(key);

  /// Šalje red: svaku operaciju čije je vreme za pokušaj došlo, najstarije prve. Pokreće se samo; aplikacija
  /// ga zove i kada se vrati u prvi plan.
  Future<void> flush() async {
    if (_disposed || _waitingForSignIn) return;
    if (_flushing) {
      _flushAgain = true;
      return;
    }
    _flushing = true;
    var restore = false;
    try {
      for (final operation in await store.pending(user.id)) {
        if (_disposed) return;
        if (operation.userId != user.id) continue;
        final due = operation.nextAttemptAt;
        if (due != null && due.isAfter(_now())) continue;
        final Result<CollaborationRequest> result;
        try {
          result = await requests.apply(
            operation.action,
            operation.requestId,
            from: operation.seen,
            idempotencyKey: operation.key,
          );
        } on RepositoryException catch (error) {
          switch (policy.outcomeOf(error.failure)) {
            case SendOutcome.waitForSignIn:
              _waitingForSignIn = true;
            case _:
              await store.updatePending(operation.afterFailure(error.failure, now: _now(), policy: policy));
          }
          _failed(error.failure);
          // Ako server nije dostupan za jednu operaciju, nije ni za ostale; sledeći put po tajmeru.
          break;
        }
        _reached();
        switch (result) {
          case Success(:final value):
            await store.saveRequest(user.id, value);
            await store.removePending(operation.key);
          case Failure(:final error):
            final rejection = RejectedOperation(
              key: operation.key,
              userId: operation.userId,
              requestId: operation.requestId,
              action: operation.action,
              reason: error,
              recordedAt: operation.recordedAt,
              rejectedAt: _now(),
            );
            await store.reject(rejection);
            _rejections.add(rejection);
            restore = true;
        }
      }
    } finally {
      _flushing = false;
    }
    // Lokalno stanje se vraća na stanje sa servera.
    if (restore) await _pull();
    if (_flushAgain) {
      _flushAgain = false;
      return flush();
    }
    await _scheduleRetry();
  }

  /// Prijava je istekla, a korisnik se ponovo prijavio: red može dalje.
  void resume() {
    _waitingForSignIn = false;
    unawaited(flush());
  }

  /// Gasi tajmere; feed pripada jednoj prijavi.
  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    _probeTimer?.cancel();
    await _statusChanged.close();
    await _rejections.close();
  }

  /// Osvežavanje sa servera u bazu. Vraća da li je uspelo; neuspeh ostaje u stanju, ne baca se.
  Future<bool> _pull() async {
    try {
      final page = await requests.requests(limit: keptOnDevice);
      final catalog = await providers.catalog();
      final names = switch (clients) {
        final clients? when AccessPolicy.canViewClients(user) => await clients.allClients(),
        _ => const <Client>[],
      };
      await store.saveRefresh(
        user.id,
        requests: page.items,
        providers: [for (final entry in catalog) entry.provider],
        clients: names,
        refreshedAt: _now(),
      );
    } on RepositoryException catch (error) {
      _failed(error.failure, refreshing: true);
      return false;
    }
    _reached(refreshed: true);
    return true;
  }

  void _reached({bool refreshed = false}) {
    _probeTimer?.cancel();
    _setStatus(ServerConnection.online, refreshed ? null : _refreshFailure);
  }

  void _failed(RepositoryFailure failure, {bool refreshing = false}) {
    // Server koji odgovori greškom je dostupan; nedostupan je samo kada odgovora nema.
    final connection = failure == RepositoryFailure.unreachable ? ServerConnection.offline : ServerConnection.online;
    _setStatus(connection, refreshing ? failure : _refreshFailure ?? failure);
    if (connection == ServerConnection.offline) _scheduleProbe();
  }

  void _setStatus(ServerConnection connection, RepositoryFailure? failure) {
    if (_disposed) return;
    final changed = connection != _connection || failure != _refreshFailure;
    _connection = connection;
    _refreshFailure = failure;
    if (changed) _statusChanged.add(null);
  }

  void _scheduleProbe() {
    if (_disposed || (_probeTimer?.isActive ?? false)) return;
    _probeTimer = Timer(probeEvery, () => unawaited(refresh()));
  }

  Future<void> _scheduleRetry() async {
    _retryTimer?.cancel();
    if (_disposed || _waitingForSignIn) return;
    final waiting = await store.pending(user.id);
    if (waiting.isEmpty) return;
    final now = _now();
    final next = waiting.map((p) => p.nextAttemptAt ?? now).reduce((a, b) => a.isBefore(b) ? a : b);
    final delay = next.isAfter(now) ? next.difference(now) : Duration.zero;
    _retryTimer = Timer(delay, () => unawaited(flush()));
  }
}

final _random = Random.secure();

/// Ključ operacije: 128 nasumičnih bitova, heksadecimalno. Pravi se na uređaju kada operacija uđe u red.
String randomKey() => [for (var i = 0; i < 16; i++) _random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
