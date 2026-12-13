import 'package:domain/domain.dart';

/// Lažna implementacija porta za obaveštenja (pravi plugin radi samo na Android-u).
final class FakeNotifications implements DeviceNotifications {
  var availability = NotificationAvailability.denied;
  final shown = <DeviceNotice>[];

  @override
  Future<NotificationStatus> status() async => NotificationStatus(availability, channelName: 'Odbijene operacije');

  @override
  Future<NotificationStatus> requestPermission() async {
    availability = NotificationAvailability.available;
    return status();
  }

  @override
  Future<bool> show(DeviceNotice notice) async {
    if (availability != NotificationAvailability.available) return false;
    shown.add(notice);
    return true;
  }
}
