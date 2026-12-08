/// Da li uređaj može da prikaže sistemsko obaveštenje.
enum NotificationAvailability {
  /// Može: platforma ima implementaciju i korisnik je dozvolio.
  available,

  /// Platforma ima implementaciju, ali korisnik nije dozvolio (ili je isključio u podešavanjima telefona).
  denied,

  /// Platforma nema implementaciju (Windows, pregledač): aplikacija radi i bez obaveštenja.
  unsupported,
}

/// Stanje obaveštenja na uređaju, kako ga javlja implementacija porta.
final class NotificationStatus {
  const NotificationStatus(this.availability, {this.channelName});

  final NotificationAvailability availability;

  /// Ime kanala u podešavanjima telefona; daje ga nativni kôd, `null` kada implementacije nema.
  final String? channelName;
}

/// Sistemsko obaveštenje koje aplikacija traži.
final class DeviceNotice {
  const DeviceNotice({required this.id, required this.title, required this.body, this.requestId});

  /// Isti [id] zamenjuje prethodno obaveštenje umesto da doda novo.
  final String id;
  final String title;
  final String body;

  /// Zahtev koji se otvara kada korisnik dodirne obaveštenje.
  final String? requestId;
}

/// Port za sistemska obaveštenja. Implementacija je sopstveni plugin (`plugins/notifications`, Android i
/// Kotlin); na platformi bez implementacije [status] je [NotificationAvailability.unsupported], a
/// [show] ne radi ništa. Aplikacija nikad ne zavisi od toga da li je obaveštenje prikazano: odbijanje se
/// uvek vidi i u aplikaciji.
abstract interface class DeviceNotifications {
  Future<NotificationStatus> status();

  /// Pita korisnika za dozvolu kada je platforma traži (Android 13+); vraća stanje posle odgovora.
  Future<NotificationStatus> requestPermission();

  /// Prikazuje obaveštenje; `false` kada nije prikazano (nema dozvole ili implementacije).
  Future<bool> show(DeviceNotice notice);

  /// Zahtevi čija su obaveštenja dodirnuta (stiže iz nativnog koda); i kada je dodir pokrenuo aplikaciju.
  Stream<String> get openedRequests;
}

/// Platforma bez implementacije: sve radi, ništa se ne prikazuje.
final class NoDeviceNotifications implements DeviceNotifications {
  const NoDeviceNotifications();

  @override
  Future<NotificationStatus> status() async => const NotificationStatus(NotificationAvailability.unsupported);

  @override
  Future<NotificationStatus> requestPermission() async => status();

  @override
  Future<bool> show(DeviceNotice notice) async => false;

  @override
  Stream<String> get openedRequests => const Stream.empty();
}
