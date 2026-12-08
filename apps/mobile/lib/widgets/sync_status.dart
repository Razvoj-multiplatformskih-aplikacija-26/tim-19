import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

/// Traka ispod naslova na ekranima koji rade bez mreže: lampica veze, vreme poslednjeg uspešnog
/// osvežavanja i, kada osvežavanje ne uspe, razlog (poslednji podaci ostaju na ekranu).
class SyncBar extends StatelessWidget implements PreferredSizeWidget {
  const SyncBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(40);

  @override
  Widget build(BuildContext context) => BlocBuilder<RequestsBloc, RequestsState>(
    builder: (context, state) {
      if (state is! RequestsLoaded) return const SizedBox(height: 40);
      final scheme = Theme.of(context).colorScheme;
      final (color, icon) = switch (state.connection) {
        ServerConnection.online => (Colors.green.shade600, Icons.cloud_done_outlined),
        ServerConnection.offline => (scheme.error, Icons.cloud_off_outlined),
        ServerConnection.unknown => (scheme.outline, Icons.cloud_queue_outlined),
      };
      final refreshed = switch (state.refreshedAt) {
        final at? => 'Osveženo u ${clockTime(at)}',
        null => 'Nije osveženo',
      };
      final failure = state.refreshFailure;
      final waiting = state.pending.length;
      return Container(
        key: const Key('stanje-veze'),
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: failure == null ? scheme.surfaceContainerHighest : scheme.errorContainer,
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                failure == null
                    ? '${connectionLabel(state.connection)} · $refreshed'
                    : '${connectionLabel(state.connection)} · $refreshed · ${refreshFailureMessage(failure)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            if (waiting > 0) ...[
              const SizedBox(width: 8),
              Badge(label: Text('$waiting'), child: const Icon(Icons.schedule_send_outlined, size: 18)),
            ],
          ],
        ),
      );
    },
  );
}

/// Oznaka na zahtevu čija operacija čeka slanje.
class PendingChip extends StatelessWidget {
  const PendingChip(this.operation, {super.key});

  final PendingOperation operation;

  @override
  Widget build(BuildContext context) => Chip(
    key: const Key('ceka-slanje'),
    avatar: const Icon(Icons.schedule_send_outlined, size: 16),
    label: Text(pendingLabel(operation)),
    visualDensity: VisualDensity.compact,
  );
}

/// Operacija koju je server odbio: šta, zašto, kada, i dalje. Ostaje dok korisnik ne potvrdi „Razumem“,
/// i posle gašenja aplikacije; vidi se na listi i u detalju zahteva.
class RejectionCard extends StatelessWidget {
  const RejectionCard(this.rejection, {super.key, this.showOpen = true});

  final RejectedOperation rejection;
  final bool showOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      key: Key('odbijeno-${rejection.key}'),
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.block, size: 18, color: scheme.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(child: Text(rejectionTitle(rejection.action), style: text.titleSmall)),
              ],
            ),
            const SizedBox(height: 4),
            Text(rejectionReason(rejection.reason), style: text.bodyMedium),
            const SizedBox(height: 4),
            Text(
              'Zahtev ${rejection.requestId.value} · napravljeno na telefonu ${dateTime(rejection.recordedAt)}, '
              'odbijeno ${dateTime(rejection.rejectedAt)}. Prikazano je stanje sa servera.',
              style: text.bodySmall,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (showOpen)
                  TextButton(
                    onPressed: () => context.go('/zahtevi/${rejection.requestId.value}'),
                    child: const Text('Otvori zahtev'),
                  ),
                TextButton(
                  onPressed: () => context.read<RequestsBloc>().add(RejectionAcknowledged(rejection.key)),
                  child: const Text('Razumem'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
