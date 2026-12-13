import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

PendingOperation cancellation() => PendingOperation(
  key: 'k-1',
  userId: owner.id,
  requestId: const RequestId('r-1'),
  action: RequestAction.cancel,
  seen: RequestStatus.sent,
  recordedAt: createdAt,
);

void main() {
  test('pravilo ponavljanja: nema veze i greška servera se ponavljaju, istekla prijava ne', () {
    expect(retriesAfter(RepositoryFailure.unreachable), isTrue);
    expect(retriesAfter(RepositoryFailure.serverError), isTrue);
    expect(retriesAfter(RepositoryFailure.sessionExpired), isFalse);
    expect(retryEvery, const Duration(seconds: 10));
  });

  group('operacija koja čeka slanje', () {
    test('ekran je odmah prikazuje kao primenjenu', () {
      expect(cancellation().applyTo(request(), by: owner).status, RequestStatus.cancelled);
    });

    test('ako je domen ne dozvoljava nad zatečenim stanjem, zahtev ostaje kakav je', () {
      final accepted = request(status: RequestStatus.accepted);
      expect(cancellation().applyTo(accepted, by: owner), accepted);
    });
  });

  test('snimak zna koja operacija čeka za koji zahtev', () {
    final snapshot = RequestsSnapshot(requests: [request()], pending: [cancellation()]);
    expect(snapshot.pendingFor(const RequestId('r-1'))?.key, 'k-1');
    expect(snapshot.pendingFor(const RequestId('r-2')), isNull);
    expect(snapshot.hasData, isFalse);
  });
}
