import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';

part 'requests_event.dart';
part 'requests_state.dart';

/// Zahtevi prijavljenog korisnika mobilne aplikacije i akcije nad njima: klijent svoje zahteve, pružalac
/// zahteve upućene njemu.
///
/// Izvor podataka je samo lokalna baza, kroz tok ([MyRequestsFeed.watch]); osvežavanje upisuje odgovor
/// servera u bazu, a ekran promenu dobija iz toka. Otkazivanje radi i bez mreže: ide u trajni red i odmah se
/// vidi uz oznaku da čeka slanje. Ostale akcije rade samo uz mrežu.
final class RequestsBloc extends Bloc<RequestsEvent, RequestsState> {
  RequestsBloc({required this.feed, required this.user}) : super(const RequestsLoading()) {
    on<_SnapshotArrived>(_onSnapshot);
    on<LoadRequests>((event, emit) => feed.refresh());
    on<RetryLoad>((event, emit) async {
      if (state is RequestsError) emit(const RequestsLoading());
      await feed.refresh();
    });
    on<RequestActionRequested>(_onAction);
    on<RequestsNoticeShown>((event, emit) {
      final current = state;
      if (current is RequestsLoaded && current.notice != null) emit(current.copyWith(notice: null));
    });
    on<RejectionAcknowledged>((event, emit) => feed.acknowledge(event.key));
    _subscription = feed.watch().listen((snapshot) => add(_SnapshotArrived(snapshot)));
  }

  final MyRequestsFeed feed;

  /// Prijavljeni korisnik; pravo na akciju proverava domen u njegovo ime.
  final User user;

  late final StreamSubscription<RequestsSnapshot> _subscription;

  /// Akcije koje rade bez mreže (idu u red): otkazivanje (klijent), prihvatanje i odbijanje (pružalac).
  /// Nijedna ne zauzima novo mesto: poslat zahtev već drži mesto kod pružaoca. Potvrda isporuke i revizija
  /// traže server (menjaju više od stanja, revizija troši jednu od tri).
  static const offlineActions = {RequestAction.cancel, RequestAction.accept, RequestAction.reject};

  /// Akcije koje ima smisla ponuditi u mobilnoj aplikaciji, po ulozi.
  List<RequestAction> get _offered => switch (user.role) {
    Role.client => const [RequestAction.cancel, RequestAction.complete, RequestAction.revise],
    Role.provider => const [RequestAction.accept, RequestAction.reject],
    Role.moderator => const [],
  };

  void _onSnapshot(_SnapshotArrived event, Emitter<RequestsState> emit) {
    final snapshot = event.snapshot;
    final current = state;
    if (!snapshot.hasData) {
      // Nikad osveženo na ovom uređaju: bez podataka nema šta da se pokaže, pa razlog i ponovni pokušaj.
      switch (snapshot.refreshFailure) {
        case final failure?:
          emit(RequestsError(RepositoryException(failure.name, failure: failure)));
        case null when state is! RequestsLoading:
          emit(const RequestsLoading());
        case null:
      }
      return;
    }
    final pending = {for (final p in snapshot.pending) p.requestId: p};
    final shown = [for (final r in snapshot.requests) pending[r.id]?.applyTo(r, by: user) ?? r]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    emit(
      RequestsLoaded(
        items: shown,
        providers: snapshot.providers,
        clients: snapshot.clients,
        actions: {
          for (final r in shown)
            r.id: [
              if (!pending.containsKey(r.id))
                for (final action in _offered)
                  if (applyAction(action, r, by: user).isSuccess) action,
            ],
        },
        pending: pending,
        rejections: snapshot.rejections,
        refreshedAt: snapshot.refreshedAt,
        connection: snapshot.connection,
        refreshFailure: snapshot.refreshFailure,
        notice: current is RequestsLoaded ? current.notice : null,
        busyId: current is RequestsLoaded ? current.busyId : null,
      ),
    );
  }

  Future<void> _onAction(RequestActionRequested event, Emitter<RequestsState> emit) async {
    final current = state;
    if (current is! RequestsLoaded || current.isBusy || current.isPending(event.id)) return;
    final request = current.byId(event.id);
    if (request == null) return;
    // Domen proverava pre slanja; server ponovo proverava i konačno odlučuje.
    if (applyAction(event.action, request, by: user) case Failure(:final error)) {
      emit(current.copyWith(notice: RequestActionRejected(event.action, error)));
      return;
    }
    if (offlineActions.contains(event.action)) {
      await feed.enqueue(event.action, request);
      _emitNotice(emit, RequestActionQueued(event.action, request.id));
      return;
    }
    emit(current.copyWith(notice: null, busyId: event.id));
    try {
      final notice = switch (await feed.applyNow(event.action, request)) {
        Success(:final value) => RequestActionDone(event.action, value),
        // Server je odbio (npr. zahtev je u međuvremenu otkazan): razlog; feed je već osvežio podatke.
        Failure(:final error) => RequestActionRejected(event.action, error),
      };
      _emitNotice(emit, notice);
    } on RepositoryException catch (cause) {
      _emitNotice(emit, RequestActionFailed(event.action, cause));
    }
  }

  void _emitNotice(Emitter<RequestsState> emit, RequestsNotice notice) {
    final now = state;
    if (now is RequestsLoaded) emit(now.copyWith(notice: notice, busyId: null));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
