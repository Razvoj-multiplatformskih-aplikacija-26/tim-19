import 'actions.dart';
import 'errors.dart';
import 'model.dart';
import 'request_status.dart';
import 'result.dart';
import 'user.dart';

// Pravilo sukoba (KT3). Operacija može biti napravljena bez mreže i stići na server mnogo kasnije, kada je
// zahtev u međuvremenu promenio neko drugi. O ishodu odlučuje server, redom kojim operacije stignu:
// **prva izmena koja stigne važi**. Vreme sa uređaja ne odlučuje (sat telefona može biti pomeren).
//
// - Zahtev je i dalje u stanju koje je korisnik video: akcija se primenjuje po pravilima domena.
// - Zahtev je već tamo gde bi ga akcija odvela, a korisnik je imao pravo na nju (ista namera, npr. klijent
//   bez mreže i moderator otkažu isti zahtev): uspeh, bez nove izmene.
// - Inače je sukob (npr. pružalac je prihvatio dok je klijent bez mreže otkazivao): [StaleRequest] sa stanjem
//   koje sada važi. Klijent operaciju izbacuje iz reda i vraća lokalno stanje na stanje sa servera.

/// Ishod akcije [action] koju je [by] napravio nad zahtevom u stanju [seen], kada je zahtev sada [current].
Result<CollaborationRequest> resolveAction(
  RequestAction action,
  CollaborationRequest current, {
  required RequestStatus seen,
  required User by,
}) {
  if (current.status == seen) return applyAction(action, current, by: by);
  if (isSameIntent(action, current, seen: seen, by: by)) return Success(current);
  return Failure(StaleRequest(current.status));
}

/// Ista namera: zahtev je već u stanju u koje ga vodi [action], i [by] je tu akciju smeo da napravi nad
/// stanjem [seen] koje je video. Važi samo za otkazivanje; ostale akcije menjaju i druge podatke (revizije),
/// pa je zatečeno drugo stanje uvek sukob.
bool isSameIntent(
  RequestAction action,
  CollaborationRequest current, {
  required RequestStatus seen,
  required User by,
}) =>
    action == RequestAction.cancel &&
    current.status == RequestStatus.cancelled &&
    applyAction(action, current.copyWith(status: seen), by: by).isSuccess;
