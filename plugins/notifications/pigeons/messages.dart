// Ugovor između Darta i Kotlina za sistemska obaveštenja. Posle izmene:
//   dart run pigeon --input pigeons/messages.dart
// pravi lib/src/messages.g.dart i android/.../Messages.g.kt (ne menjaju se ručno).
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/messages.g.dart',
    dartOptions: DartOptions(),
    kotlinOut: 'android/src/main/kotlin/rs/raf/soundconnect/notifications/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.raf.soundconnect.notifications'),
    dartPackageName: 'notifications',
  ),
)
/// Stanje koje vraća nativni kôd.
enum NativeAvailability { available, denied }

class NativeStatus {
  NativeStatus({required this.availability, required this.channelName});

  NativeAvailability availability;

  /// Ime kanala kako ga korisnik vidi u podešavanjima telefona (bira ga Kotlin).
  String channelName;
}

class NativeNotice {
  NativeNotice({required this.id, required this.title, required this.body, this.requestId});

  String id;
  String title;
  String body;
  String? requestId;
}

/// Dart zove Kotlin.
@HostApi()
abstract class NotificationsHostApi {
  NativeStatus status();

  /// Traži dozvolu POST_NOTIFICATIONS (Android 13+) i čeka odgovor korisnika.
  @async
  NativeStatus requestPermission();

  bool show(NativeNotice notice);

  /// Zahtev iz obaveštenja koje je pokrenulo aplikaciju (dodir dok je bila ugašena), jednom.
  String? takeLaunchRequest();
}

/// Kotlin zove Dart: korisnik je dodirnuo obaveštenje dok aplikacija radi.
@FlutterApi()
abstract class NotificationsFlutterApi {
  void noticeOpened(String requestId);
}
