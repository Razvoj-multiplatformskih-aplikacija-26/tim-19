import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notifications/notifications.dart';
import 'package:notifications/src/messages.g.dart';

/// Nativni deo zamenjen u testu: isti Pigeon ugovor, bez Kotlina.
final class FakeHost extends NotificationsHostApi {
  NativeAvailability availability = NativeAvailability.denied;
  bool grantOnRequest = true;
  bool missing = false;
  String? launchRequest;
  final shown = <NativeNotice>[];

  NativeStatus get _status => NativeStatus(availability: availability, channelName: 'Odbijene operacije');

  void _check() {
    if (missing) throw MissingPluginException('nema implementacije');
  }

  @override
  Future<NativeStatus> status() async {
    _check();
    return _status;
  }

  @override
  Future<NativeStatus> requestPermission() async {
    _check();
    if (grantOnRequest) availability = NativeAvailability.available;
    return _status;
  }

  @override
  Future<bool> show(NativeNotice notice) async {
    _check();
    if (availability != NativeAvailability.available) return false;
    shown.add(notice);
    return true;
  }

  @override
  Future<String?> takeLaunchRequest() async {
    _check();
    return launchRequest;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const notice = DeviceNotice(id: 'k-1', title: 'Server je odbio otkazivanje', body: 'Prihvaćen.', requestId: 'r-1');

  test('stanje i ime kanala dolaze iz nativnog koda; dozvola menja stanje', () async {
    final host = FakeHost();
    final notifications = PluginDeviceNotifications.withHost(host);
    final before = await notifications.status();
    expect(before.availability, NotificationAvailability.denied);
    expect(before.channelName, 'Odbijene operacije');
    expect(await notifications.show(notice), isFalse);

    final after = await notifications.requestPermission();
    expect(after.availability, NotificationAvailability.available);
    expect(await notifications.show(notice), isTrue);
    expect(host.shown.single.requestId, 'r-1');
  });

  test('korisnik odbije dozvolu: aplikacija radi, stanje kaže da su isključena', () async {
    final notifications = PluginDeviceNotifications.withHost(FakeHost()..grantOnRequest = false);
    expect((await notifications.requestPermission()).availability, NotificationAvailability.denied);
    expect(await notifications.show(notice), isFalse);
  });

  test('bez nativne implementacije: nedostupno, bez izuzetka', () async {
    final notifications = PluginDeviceNotifications.withHost(FakeHost()..missing = true);
    expect((await notifications.status()).availability, NotificationAvailability.unsupported);
    expect(await notifications.show(notice), isFalse);
    expect(await notifications.openedRequests.isEmpty, isTrue);
  });

  test('dodir koji je pokrenuo aplikaciju stiže prvi, pa dodiri dok radi', () async {
    final notifications = PluginDeviceNotifications.withHost(FakeHost()..launchRequest = 'r-7');
    final opened = <String>[];
    final subscription = notifications.openedRequests.listen(opened.add);
    await pumpEventQueue();
    notifications.noticeOpened('r-8');
    await pumpEventQueue();
    expect(opened, ['r-7', 'r-8']);
    await subscription.cancel();
  });

  test('platforma bez implementacije dobija NoDeviceNotifications', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final notifications = PluginDeviceNotifications.forPlatform();
    expect(notifications, isA<NoDeviceNotifications>());
    expect((await notifications.status()).availability, NotificationAvailability.unsupported);
  });
}
