import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('resolveAction: prva izmena koja stigne važi', () {
    test('zahtev u stanju koje je klijent video: otkazivanje se primenjuje', () {
      final result = resolveAction(RequestAction.cancel, request(), seen: RequestStatus.sent, by: owner);
      expect(result.valueOrNull?.status, RequestStatus.cancelled);
    });

    test('sukob: pružalac je prihvatio dok je klijent bez mreže otkazivao', () {
      final result = resolveAction(
        RequestAction.cancel,
        request(status: RequestStatus.accepted),
        seen: RequestStatus.sent,
        by: owner,
      );
      expect(result.errorOrNull, const StaleRequest(RequestStatus.accepted));
    });

    test('sukob: pružalac je odbio dok je klijent otkazivao', () {
      final result = resolveAction(
        RequestAction.cancel,
        request(status: RequestStatus.rejected),
        seen: RequestStatus.sent,
        by: owner,
      );
      expect(result.errorOrNull, const StaleRequest(RequestStatus.rejected));
    });

    test('sukob u drugom smeru: klijent je otkazao, pružaočevo prihvatanje stiže kasnije', () {
      final result = resolveAction(
        RequestAction.accept,
        request(status: RequestStatus.cancelled),
        seen: RequestStatus.sent,
        by: addressee,
      );
      expect(result.errorOrNull, const StaleRequest(RequestStatus.cancelled));
    });

    test('ista namera: moderator je već otkazao, klijentovo otkazivanje uspeva bez nove izmene', () {
      final cancelled = request(status: RequestStatus.cancelled);
      final result = resolveAction(RequestAction.cancel, cancelled, seen: RequestStatus.sent, by: owner);
      expect(result.valueOrNull, cancelled);
    });

    test('ista namera važi samo za onoga ko je smeo da otkaže: tuđ zahtev ostaje zabranjen', () {
      final result = resolveAction(
        RequestAction.cancel,
        request(status: RequestStatus.cancelled),
        seen: RequestStatus.sent,
        by: otherClient,
      );
      expect(result.errorOrNull, const StaleRequest(RequestStatus.cancelled));
    });

    test('isto stanje drugim putem nije ista namera: revizija zatečena u izradi je sukob', () {
      final result = resolveAction(
        RequestAction.revise,
        request(status: RequestStatus.inProgress),
        seen: RequestStatus.delivered,
        by: owner,
      );
      expect(result.errorOrNull, const StaleRequest(RequestStatus.inProgress));
    });
  });
}
