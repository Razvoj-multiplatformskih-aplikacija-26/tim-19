import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/dependencies.dart';
import 'package:sync/sync.dart';
import 'package:ui/ui.dart';

import 'fake_notifications.dart';

const latency = Duration(milliseconds: 50);

Future<AppDependencies> start(
  WidgetTester tester,
  String location, {
  MemoryRequestsStore? store,
  DeviceNotifications notifications = const NoDeviceNotifications(),
}) async {
  await tester.binding.setSurfaceSize(const Size(420, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final deps = AppDependencies.fake(latency: latency, store: store, notifications: notifications);
  await tester.pumpWidget(SoundConnectApp(dependencies: deps, initialLocation: location));
  await tester.pumpAndSettle();
  return deps;
}

Future<void> cancelOnDetail(WidgetTester tester) async {
  await tester.tap(find.text('Otkaži zahtev'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Otkaži zahtev'));
  await tester.pumpAndSettle();
}

/// Red se šalje sam: prvi ponovni pokušaj je posle 2 s ([retryPolicy]).
Future<void> waitForRetry(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('traka uvek kaže stanje veze i vreme osvežavanja; neuspeh ostavlja stare podatke uz razlog', (
    tester,
  ) async {
    final deps = await start(tester, '/zahtevi');
    expect(find.textContaining('Povezano sa serverom · Osveženo u'), findsOneWidget);
    deps.fake!.offline = true;
    await tester.tap(find.byTooltip('Osveži'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nema veze sa serverom · Osveženo u'), findsOneWidget);
    expect(find.byType(StatusChip), findsWidgets);
    deps.fake!.offline = false;
  });

  testWidgets('otkazivanje bez mreže odmah čeka slanje, a red se šalje sam kada se veza vrati', (tester) async {
    final deps = await start(tester, '/zahtevi/r-1');
    deps.fake!.offline = true;
    await cancelOnDetail(tester);
    expect(find.text(actionQueuedMessage(RequestAction.cancel)), findsOneWidget);
    expect(find.text('Čeka slanje · nema veze sa serverom'), findsOneWidget);
    expect(find.text('Otkazan'), findsOneWidget);
    expect(find.text('Otkaži zahtev'), findsNothing);

    deps.fake!.offline = false;
    await waitForRetry(tester);
    expect(find.byKey(const Key('ceka-slanje')), findsNothing);
    expect(find.text('Otkazan'), findsOneWidget);
    expect(find.textContaining('Povezano sa serverom'), findsOneWidget);
  });

  testWidgets('sukob: pružalac je prihvatio dok je telefon bio bez mreže; odbijanje se vidi, stanje se vraća', (
    tester,
  ) async {
    final notifications = FakeNotifications()..availability = NotificationAvailability.available;
    final deps = await start(tester, '/zahtevi/r-1', notifications: notifications);
    deps.fake!.offline = true;
    await cancelOnDetail(tester);
    deps.fake!
      ..changeOnServer(const RequestId('r-1'), RequestStatus.accepted)
      ..offline = false;
    await waitForRetry(tester);
    expect(find.text('Server je odbio otkazivanje'), findsOneWidget);
    expect(find.text('Pružalac je u međuvremenu prihvatio zahtev.'), findsOneWidget);
    expect(find.text('Prihvaćen'), findsOneWidget);
    expect(find.byKey(const Key('ceka-slanje')), findsNothing);
    expect(notifications.shown.single.title, 'Server je odbio otkazivanje');
    expect(notifications.shown.single.body, 'Pružalac je u međuvremenu prihvatio zahtev.');
    expect(notifications.shown.single.requestId, 'r-1');

    await tester.tap(find.text('Razumem'));
    await tester.pumpAndSettle();
    expect(find.text('Server je odbio otkazivanje'), findsNothing);
  });

  testWidgets('pokretanje bez mreže otvara prijavljenog korisnika i poslednje podatke', (tester) async {
    final store = MemoryRequestsStore();
    await start(tester, '/zahtevi', store: store);
    await tester.pumpWidget(const SizedBox());

    final offline = AppDependencies.fake(latency: latency, store: store)..fake!.offline = true;
    await tester.pumpWidget(SoundConnectApp(dependencies: offline, initialLocation: '/zahtevi'));
    await tester.pumpAndSettle();
    expect(find.text('Moji zahtevi'), findsWidgets);
    expect(find.byType(StatusChip), findsWidgets);
    expect(find.textContaining('Nema veze sa serverom · Osveženo u'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('odjava sa neposlatim otkazivanjem pita; „Ostani“ ne briše ništa', (tester) async {
    final deps = await start(tester, '/zahtevi/r-1');
    deps.fake!.offline = true;
    await cancelOnDetail(tester);
    await tester.pumpWidget(const SizedBox());

    await tester.pumpWidget(SoundConnectApp(dependencies: deps, initialLocation: '/podesavanja'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('odjava')));
    await tester.pumpAndSettle();
    expect(find.textContaining(pendingOnSignOutMessage(1)), findsOneWidget);
    await tester.tap(find.text('Ostani'));
    await tester.pumpAndSettle();
    expect(find.text('Odjaviti se?'), findsNothing);
    expect((deps.store as MemoryRequestsStore).pendingOperations, hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });
  group('obaveštenja (port plugina)', () {
    testWidgets('na platformi bez implementacije podešavanja kažu da nisu dostupna', (tester) async {
      await start(tester, '/podesavanja');
      expect(find.textContaining('Obaveštenja nisu dostupna na ovom uređaju.'), findsOneWidget);
      expect(find.text('Uključi'), findsNothing);
    });

    testWidgets('bez dozvole: „Uključi“ traži dozvolu, pa se vidi ime kanala iz nativnog koda', (tester) async {
      await start(tester, '/podesavanja', notifications: FakeNotifications());
      expect(find.textContaining('Obaveštenja su isključena.'), findsOneWidget);
      await tester.tap(find.text('Uključi'));
      await tester.pumpAndSettle();
      expect(find.textContaining('kanal „Odbijene operacije“'), findsOneWidget);
    });

    testWidgets('dodir na obaveštenje otvara zahtev', (tester) async {
      final notifications = FakeNotifications();
      await start(tester, '/zahtevi', notifications: notifications);
      notifications.opened.add('r-3');
      await tester.pumpAndSettle();
      expect(find.text('Zahtev može da se otkaže samo dok ga pružalac nije prihvatio.'), findsOneWidget);
    });
  });
}
