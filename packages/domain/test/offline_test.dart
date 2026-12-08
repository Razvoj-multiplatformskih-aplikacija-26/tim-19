import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

PendingOperation cancellation({int attempts = 0}) => PendingOperation(
  key: 'k-1',
  userId: owner.id,
  requestId: const RequestId('r-1'),
  action: RequestAction.cancel,
  seen: RequestStatus.sent,
  recordedAt: createdAt,
  attempts: attempts,
);

void main() {
  group('pravilo ponavljanja', () {
    test('razmak raste duplo od 2 s i ne prelazi 5 min', () {
      expect([for (var i = 1; i <= 6; i++) retryPolicy.delayAfter(i).inSeconds], [2, 4, 8, 16, 32, 64]);
      expect(retryPolicy.delayAfter(9), const Duration(minutes: 5));
      expect(retryPolicy.delayAfter(1000), const Duration(minutes: 5));
      expect(retryPolicy.delayAfter(0), Duration.zero);
    });

    test('nema veze i greška servera se ponavljaju, istekla prijava čeka prijavu', () {
      expect(retryPolicy.outcomeOf(RepositoryFailure.unreachable), SendOutcome.retryLater);
      expect(retryPolicy.outcomeOf(RepositoryFailure.serverError), SendOutcome.retryLater);
      expect(retryPolicy.outcomeOf(RepositoryFailure.sessionExpired), SendOutcome.waitForSignIn);
    });

    test('neuspeo pokušaj pamti razlog, broj pokušaja i vreme sledećeg', () {
      final now = DateTime.utc(2026, 12, 8, 10);
      final once = cancellation().afterFailure(RepositoryFailure.unreachable, now: now);
      final twice = once.afterFailure(RepositoryFailure.serverError, now: now);
      expect(
        [once.attempts, once.nextAttemptAt, once.lastFailure],
        [1, now.add(const Duration(seconds: 2)), RepositoryFailure.unreachable],
      );
      expect([twice.attempts, twice.nextAttemptAt], [2, now.add(const Duration(seconds: 4))]);
      expect(twice.key, 'k-1');
    });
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
