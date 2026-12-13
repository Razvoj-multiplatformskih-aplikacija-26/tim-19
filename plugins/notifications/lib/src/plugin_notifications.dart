import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'messages.g.dart';

/// Adapter: port [DeviceNotifications] iz domena nad Kotlin kodom (Pigeon). Na platformi bez implementacije
/// (Windows, pregledač) ili kada nativni deo ne odgovori, ponaša se kao [NoDeviceNotifications]: aplikacija
/// radi, a stanje kaže da obaveštenja nisu dostupna.
final class PluginDeviceNotifications implements DeviceNotifications {
  const PluginDeviceNotifications._(this._host);

  /// Implementacija za tekuću platformu.
  static DeviceNotifications forPlatform() => !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? PluginDeviceNotifications._(NotificationsHostApi())
      : const NoDeviceNotifications();

  /// Za testove: lažni nativni deo.
  @visibleForTesting
  factory PluginDeviceNotifications.withHost(NotificationsHostApi host) = PluginDeviceNotifications._;

  final NotificationsHostApi _host;

  @override
  Future<NotificationStatus> status() => _guard(_host.status);

  @override
  Future<NotificationStatus> requestPermission() => _guard(_host.requestPermission);

  @override
  Future<bool> show(DeviceNotice notice) async {
    try {
      return await _host.show(NativeNotice(id: notice.id, title: notice.title, body: notice.body));
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<NotificationStatus> _guard(Future<NativeStatus> Function() call) async {
    const unsupported = NotificationStatus(NotificationAvailability.unsupported);
    try {
      final status = await call();
      final availability = switch (status.availability) {
        NativeAvailability.available => NotificationAvailability.available,
        NativeAvailability.denied => NotificationAvailability.denied,
      };
      return NotificationStatus(availability, channelName: status.channelName);
    } on MissingPluginException {
      return unsupported;
    } on PlatformException {
      return unsupported;
    }
  }
}
