# notifications

Sopstveni Flutter plugin za sistemska obaveštenja u mobilnoj aplikaciji SoundConnect. Kada server odbije
operaciju napravljenu bez mreže (na primer otkazivanje zahteva koji je pružalac u međuvremenu prihvatio),
telefon prikaže obaveštenje; dodir otvara taj zahtev.

- **Port:** `DeviceNotifications` u `packages/domain` (čist Dart). Aplikacija zna samo za port.
- **Adapter:** `PluginDeviceNotifications` (`lib/src/plugin_notifications.dart`) poziva nativni deo kroz Pigeon.
- **Nativni deo:** `android/src/main/kotlin/.../NotificationsPlugin.kt`: kanal „Odbijene operacije“,
  dozvola `POST_NOTIFICATIONS` (Android 13+), prikaz i dodir (Kotlin javlja Dartu kroz `NotificationsFlutterApi`).
  Bez biblioteke sa pub.dev-a, samo Android API.
- **Bez implementacije (Windows, pregledač) ili bez dozvole:** aplikacija radi, podešavanja kažu da obaveštenja
  nisu dostupna ili su isključena, a odbijanje se i dalje vidi u aplikaciji.

## Ugovor (Pigeon)

Ugovor je u `pigeons/messages.dart`. Posle izmene, iz ovog foldera:

```
dart run pigeon --input pigeons/messages.dart
```

Pravi `lib/src/messages.g.dart` i `android/.../Messages.g.kt`; ti fajlovi se ne menjaju ručno.

## Testovi

`flutter test`: adapter nad lažnim nativnim delom (isti Pigeon ugovor): stanje i ime kanala, dozvola odbijena,
nema implementacije, dodir koji je pokrenuo aplikaciju i dodir dok radi.
