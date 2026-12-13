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
// dok je server ne odbije. Pravilo ponavljanja je [retriesAfter], pravilo sukoba `resolveAction` (sync.dart).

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

  /// Kako zahtev izgleda dok operacija čeka: kao da je primenjena, ako je domen dozvoljava.
  CollaborationRequest applyTo(CollaborationRequest request, {required User by}) =>
      applyAction(action, request, by: by).valueOrNull ?? request;

  @override
  bool operator ==(Object other) =>
      other is PendingOperation &&
      other.key == key &&
      other.userId == userId &&
      other.requestId == requestId &&
      other.action == action &&
      other.seen == seen &&
      other.recordedAt == recordedAt;

  @override
  int get hashCode => Object.hash(key, userId, requestId, action, seen, recordedAt);

  @override
  String toString() => 'PendingOperation($key, ${action.name} ${requestId.value})';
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

/// Zahtevi prijavljenog korisnika, prvo iz lokalne baze. Implementacija je u mobilnoj aplikaciji
/// (`LocalFirstRequests`, drift): čuva odgovore servera u bazi i šalje red; ekran i Bloc ne znaju da li je mreža tu.
abstract interface class MyRequestsFeed {
  /// Lokalna baza za prijavljenog korisnika; nova vrednost posle svake promene.
  Stream<RequestsSnapshot> watch();

  /// Osvežavanje sa servera. Ne baca izuzetak: neuspeh ostaje u [RequestsSnapshot.refreshFailure], a
  /// poslednji podaci ostaju u bazi.
  Future<void> refresh();

  /// Upisuje operaciju u trajni red (radi i bez mreže) i pokušava da je pošalje.
  Future<void> enqueue(RequestAction action, CollaborationRequest request);

  /// Akcija koja radi samo uz mrežu (potvrda isporuke, revizija); uspeh se upisuje u bazu. Bez mreže baca
  /// [RepositoryException].
  Future<Result<CollaborationRequest>> applyNow(RequestAction action, CollaborationRequest request);

  /// Korisnik je video odbijenu operaciju.
  Future<void> acknowledge(String key);
}

/// Pravilo ponavljanja reda (isto je zapisano u `docs/sinhronizacija.md`):
///
/// - red šalje odmah posle upisa, pri pokretanju aplikacije, pri povratku u prvi plan i na svakih
///   [retryEvery] dok ima neposlatih operacija ili dok server nije dostupan;
/// - ponavlja posle greške za koju je [retriesAfter] `true` (nema veze, greška servera); ne staje dok ne uspe;
/// - istekla prijava: red staje i čeka da se isti korisnik ponovo prijavi;
/// - server je odbio pravilom (greška iz domena): operacija izlazi iz reda i ne šalje se ponovo.
const retryEvery = Duration(seconds: 10);

/// Da li red ponovo šalje operaciju posle ove greške.
bool retriesAfter(RepositoryFailure failure) => switch (failure) {
  RepositoryFailure.unreachable || RepositoryFailure.serverError => true,
  RepositoryFailure.sessionExpired => false,
};
