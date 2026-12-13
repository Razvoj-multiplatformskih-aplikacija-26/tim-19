import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';

import '../dependencies.dart';

/// Prijavljeni korisnik i odjava; nad lažnim portom i prekidači za demonstraciju stanja ekrana.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Odjava sa neposlatim operacijama pita korisnika: one ostaju na telefonu i šalju se tek kada se isti
  /// korisnik ponovo prijavi, nikad u ime drugog.
  Future<void> _signOut() async {
    final requests = context.read<RequestsBloc>().state;
    final waiting = requests is RequestsLoaded ? requests.pending.length : 0;
    if (waiting > 0) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Odjaviti se?'),
          content: Text(
            '${pendingOnSignOutMessage(waiting)} Ostaće na telefonu i biće poslate kada se ponovo prijavite '
            'istim nalogom.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Ostani')),
            FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Odjavi se')),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    context.read<SessionBloc>().add(const SignOutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    final fake = deps.fake;
    final user = context.read<RequestsBloc>().user;
    return Scaffold(
      appBar: AppBar(title: const Text('Podešavanja')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(user.name),
            subtitle: Text(user.role == Role.provider ? 'Pružalac usluga' : 'Klijent'),
          ),
          ListTile(
            key: const Key('odjava'),
            leading: const Icon(Icons.logout),
            title: const Text('Odjavi se'),
            onTap: _signOut,
          ),
          const ListTile(
            leading: Icon(Icons.offline_bolt_outlined),
            title: Text('Rad bez mreže'),
            subtitle: Text(
              'Zahtevi su sačuvani na telefonu i vide se i bez mreže. Izmene bez mreže (otkazivanje, prihvatanje, '
              'odbijanje) čekaju na telefonu i šalju se same čim se veza vrati. Odjava briše sačuvane podatke, osim operacija koje još nisu poslate.',
            ),
          ),
          const _NotificationsTile(),
          const Divider(),
          if (fake == null)
            const ListTile(
              leading: Icon(Icons.dns_outlined),
              title: Text('Aplikacija radi nad serverom.'),
              subtitle: Text('Grešku veze pokazuje zaustavljen server (docker compose stop server).'),
            )
          else ...[
            SwitchListTile(
              key: const Key('bez-mreze'),
              secondary: const Icon(Icons.wifi_off),
              title: const Text('Telefon bez mreže'),
              subtitle: const Text('Svaki poziv porta ne uspeva dok je uključeno'),
              value: fake.offline,
              onChanged: (on) => setState(() => fake.offline = on),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.cloud_off_outlined),
              title: const Text('Sledeći zahtev vraća grešku'),
              subtitle: const Text('Simulira prekid veze pri sledećem pozivu porta'),
              value: fake.failingRequests > 0,
              onChanged: (on) => setState(() => fake.failingRequests = on ? 1 : 0),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.inbox_outlined),
              title: const Text('Sledeća lista zahteva je prazna'),
              subtitle: const Text('Prikazuje prazan ekran sa zahtevima'),
              value: fake.emptyResponses > 0,
              onChanged: (on) => setState(() => fake.emptyResponses = on ? 1 : 0),
            ),
            ListTile(
              leading: const Icon(Icons.timer_off_outlined),
              title: const Text('Prijava ističe sada'),
              subtitle: const Text(sessionExpiredMessage),
              onTap: () => deps.fakeSessions?.expire(),
            ),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Ponovo učitaj zahteve'),
              onTap: () {
                context.read<RequestsBloc>().add(const LoadRequests());
                setState(() {});
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// Sistemska obaveštenja o odbijenim operacijama (sopstveni plugin). Stanje i ime kanala daje nativni kôd;
/// dozvola se traži tek kada korisnik dodirne „Uključi“. Na Windows-u kaže da nisu dostupna.
class _NotificationsTile extends StatefulWidget {
  const _NotificationsTile();

  @override
  State<_NotificationsTile> createState() => _NotificationsTileState();
}

class _NotificationsTileState extends State<_NotificationsTile> {
  late Future<NotificationStatus> _status = context.read<AppDependencies>().notifications.status();

  void _enable() {
    final request = context.read<AppDependencies>().notifications.requestPermission();
    setState(() {
      _status = request;
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<NotificationStatus>(
    future: _status,
    builder: (context, snapshot) {
      final status = snapshot.data;
      return ListTile(
        key: const Key('obavestenja'),
        leading: Icon(
          status?.availability == NotificationAvailability.available
              ? Icons.notifications_active_outlined
              : Icons.notifications_off_outlined,
        ),
        title: const Text('Obaveštenja o odbijanju'),
        subtitle: Text(status == null ? 'Proveravam…' : notificationStatusMessage(status)),
        trailing: status?.availability == NotificationAvailability.denied
            ? TextButton(onPressed: _enable, child: const Text('Uključi'))
            : null,
      );
    },
  );
}
