part of 'requests_bloc.dart';

sealed class RequestsState extends Equatable {
  const RequestsState();

  @override
  List<Object?> get props => const [];
}

final class RequestsLoading extends RequestsState {
  const RequestsLoading();
}

/// Na uređaju još nema podataka, a osvežavanje nije uspelo (prvo pokretanje bez mreže).
final class RequestsError extends RequestsState {
  const RequestsError(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}

final class RequestsLoaded extends RequestsState {
  const RequestsLoaded({
    required this.items,
    required this.providers,
    this.clients = const {},
    this.actions = const {},
    this.pending = const {},
    this.rejections = const [],
    this.refreshedAt,
    this.connection = ServerConnection.unknown,
    this.refreshFailure,
    this.notice,
    this.busyId,
  });

  /// Zahtevi koje korisnik vidi (klijent svoje, pružalac upućene njemu), najnoviji prvi, sa operacijama iz
  /// reda kao da su primenjene. Prazna lista je prazno stanje, ne greška.
  final List<CollaborationRequest> items;
  final Map<ProviderId, Provider> providers;

  /// Imena klijenata (samo za pružaoca).
  final Map<ClientId, Client> clients;

  /// Akcije koje domen dozvoljava prijavljenom korisniku, po zahtevu; ekran nudi samo njih.
  final Map<RequestId, List<RequestAction>> actions;

  /// Operacije koje čekaju slanje, po zahtevu.
  final Map<RequestId, PendingOperation> pending;

  /// Operacije koje je server odbio, a korisnik ih još nije potvrdio.
  final List<RejectedOperation> rejections;

  /// Poslednje uspešno osvežavanje sa servera.
  final DateTime? refreshedAt;
  final ServerConnection connection;

  /// Zašto poslednje osvežavanje nije uspelo; poslednji podaci ostaju na ekranu.
  final RepositoryFailure? refreshFailure;

  final RequestsNotice? notice;

  /// Zahtev nad kojim akcija koja traži mrežu upravo traje.
  final RequestId? busyId;

  bool get isBusy => busyId != null;

  bool isPending(RequestId id) => pending.containsKey(id);

  CollaborationRequest? byId(RequestId id) => items.where((r) => r.id == id).firstOrNull;

  Provider? providerOf(CollaborationRequest request) => providers[request.providerId];

  String clientName(CollaborationRequest request) => clients[request.clientId]?.name ?? request.clientId.value;

  List<RequestAction> actionsFor(CollaborationRequest request) => actions[request.id] ?? const [];

  /// Odbijene operacije za jedan zahtev (detalj).
  List<RejectedOperation> rejectionsFor(RequestId id) => [
    for (final r in rejections)
      if (r.requestId == id) r,
  ];

  /// Pravilo iz domena odlučuje da li se nudi dugme za otkazivanje.
  bool canCancel(CollaborationRequest request) => actionsFor(request).contains(RequestAction.cancel);

  /// Zašto aktivan zahtev više ne može da se otkaže; `null` za poslat ili završen zahtev.
  DomainError? whyNotCancellable(CollaborationRequest request) =>
      request.status.isFinal ? null : canCancelByClient(request).errorOrNull;

  RequestsLoaded copyWith({required RequestsNotice? notice, RequestId? busyId}) => RequestsLoaded(
    items: items,
    providers: providers,
    clients: clients,
    actions: actions,
    pending: pending,
    rejections: rejections,
    refreshedAt: refreshedAt,
    connection: connection,
    refreshFailure: refreshFailure,
    notice: notice,
    busyId: busyId,
  );

  @override
  List<Object?> get props => [
    items,
    providers,
    clients,
    actions,
    pending,
    rejections,
    refreshedAt,
    connection,
    refreshFailure,
    notice,
    busyId,
  ];
}

sealed class RequestsNotice extends Equatable {
  const RequestsNotice(this.action);

  final RequestAction action;

  @override
  List<Object?> get props => [action];
}

final class RequestActionDone extends RequestsNotice {
  const RequestActionDone(super.action, this.request);

  final CollaborationRequest request;

  @override
  List<Object?> get props => [action, request];
}

/// Operacija je upisana u red na uređaju i šalje se sama kada server bude dostupan.
final class RequestActionQueued extends RequestsNotice {
  const RequestActionQueued(super.action, this.id);

  final RequestId id;

  @override
  List<Object?> get props => [action, id];
}

/// Pravilo je odbilo akciju: domen na klijentu pre slanja, ili server.
final class RequestActionRejected extends RequestsNotice {
  const RequestActionRejected(super.action, this.error);

  final DomainError error;

  @override
  List<Object?> get props => [action, error];
}

/// Akcija traži mrežu, a server nije odgovorio.
final class RequestActionFailed extends RequestsNotice {
  const RequestActionFailed(super.action, this.cause);

  final Object cause;

  @override
  List<Object?> get props => [action, cause];
}
