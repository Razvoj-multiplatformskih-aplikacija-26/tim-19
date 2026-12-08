part of 'requests_bloc.dart';

sealed class RequestsEvent {
  const RequestsEvent();
}

/// Osvežavanje sa servera (pokretanje, povlačenje liste, dugme ⟳). Podaci stižu iz lokalne baze.
final class LoadRequests extends RequestsEvent {
  const LoadRequests();
}

final class RetryLoad extends RequestsEvent {
  const RetryLoad();
}

/// Akcija nad zahtevom: klijent otkazuje, potvrđuje isporuku ili traži reviziju; pružalac prihvata ili odbija.
final class RequestActionRequested extends RequestsEvent {
  const RequestActionRequested(this.action, this.id);

  final RequestAction action;
  final RequestId id;
}

/// Klijent otkazuje svoj zahtev; radi i bez mreže.
final class CancelRequest extends RequestActionRequested {
  const CancelRequest(RequestId id) : super(RequestAction.cancel, id);
}

/// Ekran je prikazao obaveštenje, pa ga stanje više ne nosi.
final class RequestsNoticeShown extends RequestsEvent {
  const RequestsNoticeShown();
}

/// Korisnik je video da je server odbio operaciju ([RejectedOperation.key]).
final class RejectionAcknowledged extends RequestsEvent {
  const RejectionAcknowledged(this.key);

  final String key;
}

final class _SnapshotArrived extends RequestsEvent {
  const _SnapshotArrived(this.snapshot);

  final RequestsSnapshot snapshot;
}
