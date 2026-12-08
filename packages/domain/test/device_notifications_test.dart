import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('platforma bez implementacije: nedostupno, ništa se ne prikazuje, nema dodira', () async {
    const notifications = NoDeviceNotifications();
    expect((await notifications.status()).availability, NotificationAvailability.unsupported);
    expect((await notifications.requestPermission()).channelName, isNull);
    expect(await notifications.show(const DeviceNotice(id: 'k', title: 't', body: 'b')), isFalse);
    expect(await notifications.openedRequests.isEmpty, isTrue);
  });
}
