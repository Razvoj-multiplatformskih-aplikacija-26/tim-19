import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../widgets/sync_status.dart';

/// Zahtevi prijavljenog korisnika: klijent vidi svoje, pružalac zahteve upućene njemu. Radi i bez mreže:
/// podaci su iz lokalne baze, traka ispod naslova kaže stanje veze i kada je poslednji put osveženo,
/// operacije koje čekaju slanje imaju oznaku, a odbijene stoje na vrhu dok ih korisnik ne potvrdi.
class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.read<RequestsBloc>().user;
    final isProvider = user.role == Role.provider;
    return Scaffold(
      appBar: AppBar(
        title: Text(isProvider ? 'Upućeni zahtevi' : 'Moji zahtevi'),
        actions: [
          IconButton(
            tooltip: 'Osveži',
            onPressed: () => context.read<RequestsBloc>().add(const LoadRequests()),
            icon: const Icon(Icons.refresh),
          ),
        ],
        bottom: const SyncBar(),
      ),
      body: BlocBuilder<RequestsBloc, RequestsState>(
        builder: (context, state) => switch (state) {
          RequestsLoading() => const LoadingView(),
          RequestsError(:final cause) => ErrorView(
            message: '${failureMessage(cause)} Na telefonu još nema sačuvanih zahteva.',
            onRetry: () => context.read<RequestsBloc>().add(const RetryLoad()),
          ),
          RequestsLoaded(:final items, :final rejections) => RefreshIndicator(
            onRefresh: () async => context.read<RequestsBloc>().add(const LoadRequests()),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final rejection in rejections) ...[RejectionCard(rejection), const SizedBox(height: 12)],
                if (items.isEmpty)
                  isProvider
                      ? const EmptyView(
                          title: 'Još nema zahteva',
                          message: 'Kada vam klijent pošalje zahtev za saradnju, pojaviće se ovde.',
                        )
                      : EmptyView(
                          title: 'Još nema zahteva',
                          message: 'Izaberite pružaoca u katalogu i pošaljite prvi zahtev za saradnju.',
                          action: FilledButton(
                            onPressed: () => context.go('/katalog'),
                            child: const Text('Otvori katalog'),
                          ),
                        ),
                for (final request in items) ...[_RequestTile(state: state, request: request, isProvider: isProvider)],
              ],
            ),
          ),
        },
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({required this.state, required this.request, required this.isProvider});

  final RequestsLoaded state;
  final CollaborationRequest request;
  final bool isProvider;

  @override
  Widget build(BuildContext context) {
    final title = isProvider ? state.clientName(request) : state.providerOf(request)?.name ?? request.providerId.value;
    final pending = state.pending[request.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          key: Key('zahtev-${request.id.value}'),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          title: Text(title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${request.service.label} · ${formatDate(request.createdAt)}'),
              if (pending != null) Padding(padding: const EdgeInsets.only(top: 6), child: PendingChip(pending)),
            ],
          ),
          trailing: StatusChip(request.status),
          onTap: () => context.go('/zahtevi/${request.id.value}'),
        ),
      ),
    );
  }
}
