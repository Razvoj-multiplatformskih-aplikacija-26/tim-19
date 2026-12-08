import 'package:collection/collection.dart';
import 'package:meta/meta.dart';

import 'actions.dart';
import 'errors.dart';
import 'identifiers.dart';
import 'model.dart';
import 'ports.dart';
import 'request_status.dart';
import 'result.dart';
import 'user.dart';

// Rad bez mreže (KT3). Ekran zahteva čita samo lokalnu bazu, kroz tok; odgovor servera se upisuje u bazu.
// Operacija napravljena bez mreže čeka u trajnom redu u bazi i šalje se sama, sa ključem, dok ne uspe ili
// dok je server ne odbije. Pravilo ponavljanja je [RetryPolicy], pravilo sukoba `resolveAction` (sync.dart).

/// Da li je server dostupan, po poslednjem pokušaju razgovora sa njim.
enum ServerConnection {
  /// Još nije bilo pokušaja (aplikacija se upravo pokrenula).
  unknown,
  online,
  offline,
}

/// Operacija koja čeka slanje serveru. Ključ ([key]) nastaje kada se operacija upiše u red i šalje se uz
/// svaki pokušaj, pa server istu operaciju primenjuje tačno jednom.
@immutable
final class PendingOperation {
  const PendingOperation({
    required this.key,
    required this.userId,
    required this.requestId,
    required this.action,
    required this.seen,
    required this.recordedAt,
    this.attempts = 0,
    this.nextAttemptAt,
    this.lastFailure,
  });

  final String key;

  /// Korisnik koji je napravio operaciju; red je nikad ne šalje u ime drugog.
  final UserId userId;
  final RequestId requestId;
  final RequestAction action;

  /// Stanje zahteva koje je korisnik video (server po njemu prepoznaje sukob).
  final RequestStatus seen;

  /// Kada je operacija napravljena na uređaju (prikazuje se; ne odlučuje o sukobu).
  final DateTime recordedAt;

  final int attempts;
  final DateTime? nextAttemptAt;

  /// Zašto poslednji pokušaj nije uspeo (nema veze, greška servera); `null` pre prvog pokušaja.
  final RepositoryFailure? lastFailure;

  /// Kako zahtev izgleda dok operacija čeka: kao da je primenjena, ako je domen dozvoljava.
  CollaborationRequest applyTo(CollaborationRequest request, {required User by}) =>
      applyAction(action, request, by: by).valueOrNull ?? request;

  PendingOperation afterFailure(RepositoryFailure failure, {required DateTime now, RetryPolicy policy = retryPolicy}) =>
      PendingOperation(
        key: key,
        userId: userId,
        requestId: requestId,
        action: action,
        seen: seen,
        recordedAt: recordedAt,
        attempts: attempts + 1,
        nextAttemptAt: now.add(policy.delayAfter(attempts + 1)),
        lastFailure: failure,
      );

  @override
  bool operator ==(Object other) =>
      other is PendingOperation &&
      other.key == key &&
      other.userId == userId &&
      other.requestId == requestId &&
      other.action == action &&
      other.seen == seen &&
      other.recordedAt == recordedAt &&
      other.attempts == attempts &&
      other.nextAttemptAt == nextAttemptAt &&
      other.lastFailure == lastFailure;

  @override
  int get hashCode =>
      Object.hash(key, userId, requestId, action, seen, recordedAt, attempts, nextAttemptAt, lastFailure);

  @override
  String toString() => 'PendingOperation($key, ${action.name} ${requestId.value}, pokušaja $attempts)';
}

/// Operacija koju je server odbio. Izašla je iz reda i ne šalje se ponovo; ostaje dok je korisnik ne vidi i
/// ne potvrdi, i posle gašenja aplikacije.
@immutable
final class RejectedOperation {
  const RejectedOperation({
    required this.key,
    required this.userId,
    required this.requestId,
    required this.action,
    required this.reason,
    required this.recordedAt,
    required this.rejectedAt,
  });

  final String key;
  final UserId userId;
  final RequestId requestId;
  final RequestAction action;

  /// Razlog iz domena (npr. [StaleRequest] kada je pružalac u međuvremenu prihvatio zahtev).
  final DomainError reason;

  /// Kada je operacija napravljena na uređaju.
  final DateTime recordedAt;

  /// Kada je server odbio.
  final DateTime rejectedAt;

  @override
  bool operator ==(Object other) =>
      other is RejectedOperation &&
      other.key == key &&
      other.userId == userId &&
      other.requestId == requestId &&
      other.action == action &&
      other.reason == reason &&
      other.recordedAt == recordedAt &&
      other.rejectedAt == rejectedAt;

  @override
  int get hashCode => Object.hash(key, userId, requestId, action, reason, recordedAt, rejectedAt);

  @override
  String toString() => 'RejectedOperation($key, ${action.name} ${requestId.value}, $reason)';
}

/// Ono što ekran zahteva zna u jednom trenutku, iz lokalne baze.
@immutable
final class RequestsSnapshot {
  const RequestsSnapshot({
    this.requests = const [],
    this.providers = const {},
    this.clients = const {},
    this.pending = const [],
    this.rejections = const [],
    this.refreshedAt,
    this.connection = ServerConnection.unknown,
    this.refreshFailure,
  });

  /// Zahtevi sa servera (poslednje uspešno osvežavanje), bez operacija iz reda.
  final List<CollaborationRequest> requests;
  final Map<ProviderId, Provider> providers;
  final Map<ClientId, Client> clients;

  /// Operacije koje čekaju slanje, najstarije prve.
  final List<PendingOperation> pending;
  final List<RejectedOperation> rejections;

  /// Poslednje uspešno osvežavanje sa servera; `null` dok ga nije bilo.
  final DateTime? refreshedAt;
  final ServerConnection connection;

  /// Zašto poslednje osvežavanje nije uspelo; `null` kada je uspelo.
  final RepositoryFailure? refreshFailure;

  bool get hasData => refreshedAt != null;

  PendingOperation? pendingFor(RequestId id) => pending.where((p) => p.requestId == id).firstOrNull;

  RequestsSnapshot copyWith({
    ServerConnection? connection,
    RepositoryFailure? refreshFailure,
    bool clearFailure = false,
  }) => RequestsSnapshot(
    requests: requests,
    providers: providers,
    clients: clients,
    pending: pending,
    rejections: rejections,
    refreshedAt: refreshedAt,
    connection: connection ?? this.connection,
    refreshFailure: clearFailure ? null : refreshFailure ?? this.refreshFailure,
  );

  @override
  bool operator ==(Object other) =>
      other is RequestsSnapshot &&
      const ListEquality<CollaborationRequest>().equals(other.requests, requests) &&
      const MapEquality<ProviderId, Provider>().equals(other.providers, providers) &&
      const MapEquality<ClientId, Client>().equals(other.clients, clients) &&
      const ListEquality<PendingOperation>().equals(other.pending, pending) &&
      const ListEquality<RejectedOperation>().equals(other.rejections, rejections) &&
      other.refreshedAt == refreshedAt &&
      other.connection == connection &&
      other.refreshFailure == refreshFailure;

  @override
  int get hashCode => Object.hash(
    const ListEquality<CollaborationRequest>().hash(requests),
    const MapEquality<ProviderId, Provider>().hash(providers),
    const MapEquality<ClientId, Client>().hash(clients),
    const ListEquality<PendingOperation>().hash(pending),
    const ListEquality<RejectedOperation>().hash(rejections),
    refreshedAt,
    connection,
    refreshFailure,
  );
}

/// Lokalna baza na uređaju (mobilna: SQLite preko drift-a; testovi: u memoriji). Sve je po korisniku:
/// ko se prijavi posle drugog vidi samo svoje podatke i svoj red.
abstract interface class LocalRequestsStore {
  /// Korisnik poslednje prijave, da se aplikacija bez mreže otvori prijavljena.
  Future<User?> savedUser();

  Future<void> saveUser(User user);

  Future<void> forgetUser();

  /// Podaci korisnika [user]: zahtevi, imena, red i nepotvrđena odbijanja. Nova vrednost posle svake promene.
  /// [RequestsSnapshot.connection] i [RequestsSnapshot.refreshFailure] baza ne zna; dodaje ih feed.
  Stream<RequestsSnapshot> watch(UserId user);

  /// Uspešno osvežavanje: zamenjuje zahteve i imena korisnika [user] odgovorom servera.
  Future<void> saveRefresh(
    UserId user, {
    required List<CollaborationRequest> requests,
    required List<Provider> providers,
    required List<Client> clients,
    required DateTime refreshedAt,
  });

  /// Jedan zahtev posle uspešne akcije (odgovor servera).
  Future<void> saveRequest(UserId user, CollaborationRequest request);

  Future<void> enqueue(PendingOperation operation);

  /// Red korisnika [user], najstarije operacije prve.
  Future<List<PendingOperation>> pending(UserId user);

  /// Posle neuspelog pokušaja: broj pokušaja, sledeći pokušaj i razlog.
  Future<void> updatePending(PendingOperation operation);

  /// Server je primenio operaciju [key] i njegov odgovor je upisan ([saveRequest]).
  Future<void> removePending(String key);

  /// Server je odbio: operacija izlazi iz reda i postaje odbijanje koje korisnik mora da vidi.
  Future<void> reject(RejectedOperation rejection);

  Future<void> acknowledge(String key);

  /// Odjava ili istek prijave: briše podatke prijave korisnika [user] (zahteve, imena, vreme osvežavanja),
  /// a neposlate operacije i nepotvrđena odbijanja ostaju za istog korisnika.
  Future<void> clearSession(UserId user);
}

/// Zahtevi prijavljenog korisnika, prvo iz lokalne baze. Implementacija (`packages/sync`) čuva odgovore
/// servera u bazi i šalje red; ekran i Bloc ne znaju da li je mreža tu.
abstract interface class MyRequestsFeed {
  /// Lokalna baza za prijavljenog korisnika; nova vrednost posle svake promene.
  Stream<RequestsSnapshot> watch();

  /// Osvežavanje sa servera. Ne baca izuzetak: neuspeh ostaje u [RequestsSnapshot.refreshFailure], a
  /// poslednji podaci ostaju u bazi.
  Future<void> refresh();

  /// Upisuje operaciju u trajni red (radi i bez mreže) i pokušava da je pošalje.
  Future<void> enqueue(RequestAction action, CollaborationRequest request);

  /// Akcija koja radi samo uz mrežu (prihvatanje, revizija…); uspeh se upisuje u bazu. Bez mreže baca
  /// [RepositoryException].
  Future<Result<CollaborationRequest>> applyNow(RequestAction action, CollaborationRequest request);

  /// Korisnik je video odbijenu operaciju.
  Future<void> acknowledge(String key);
}

/// Pravilo ponavljanja reda. Isto je zapisano u README-u (odeljak „Rad bez mreže“).
///
/// - Red šalje pri pokretanju aplikacije, posle prijave, kada se veza vrati i po tajmeru.
/// - Ponavlja: nema veze, server ne odgovara na vreme, odgovor 5xx ili nečitljiv odgovor, ista operacija je
///   još u toku na serveru. Razmak raste: [first], pa duplo, najviše [max]. Ne staje dok ne uspe.
/// - Staje i čeka prijavu: istekla prijava (šalje se samo u ime istog korisnika, posle njegove prijave).
/// - Ne ponavlja: server je odbio pravilom (4xx sa kodom iz domena); operacija izlazi iz reda.
@immutable
final class RetryPolicy {
  const RetryPolicy({this.first = const Duration(seconds: 2), this.max = const Duration(minutes: 5)});

  final Duration first;
  final Duration max;

  /// Razmak posle [attempts] neuspelih pokušaja: 2 s, 4 s, 8 s … najviše 5 min.
  Duration delayAfter(int attempts) {
    if (attempts <= 0) return Duration.zero;
    final micros = first.inMicroseconds * (1 << (attempts - 1).clamp(0, 30));
    return micros >= max.inMicroseconds ? max : Duration(microseconds: micros);
  }

  /// Šta red radi sa operacijom posle neuspelog pokušaja.
  SendOutcome outcomeOf(RepositoryFailure failure) => switch (failure) {
    RepositoryFailure.unreachable || RepositoryFailure.serverError => SendOutcome.retryLater,
    RepositoryFailure.sessionExpired => SendOutcome.waitForSignIn,
  };
}

const retryPolicy = RetryPolicy();

/// Ishod jednog pokušaja slanja operacije iz reda.
enum SendOutcome {
  /// Server je primenio operaciju (ili je već bila primenjena); izlazi iz reda.
  done,

  /// Server je odbio; izlazi iz reda kao [RejectedOperation].
  rejected,

  /// Privremena greška; ostaje u redu za sledeći pokušaj.
  retryLater,

  /// Prijava je istekla; ostaje u redu dok se isti korisnik ponovo ne prijavi.
  waitForSignIn,
}
