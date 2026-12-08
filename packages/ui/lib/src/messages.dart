import 'package:domain/domain.dart';

import 'labels.dart';

/// Poruka na srpskom za svaku grešku pravila. Switch je iscrpan: nova greška u domenu ne prolazi
/// analizu dok ne dobije poruku.
String domainErrorMessage(DomainError error) => switch (error) {
  InvalidTransition(:final from, :final to) => 'Zahtev ne može da pređe iz stanja „${from.label}“ u „${to.label}“.',
  CancelNotAllowed() => 'Zahtev može da se otkaže samo dok ga pružalac nije prihvatio.',
  RevisionLimitReached(:final max) => 'Iskorišćene su sve revizije ($max).',
  NoFreeSlots() => 'Pružalac trenutno nema slobodnih mesta.',
  NoteTooLong(:final length, :final max) => 'Napomena je predugačka: $length od najviše $max znakova.',
  NoteEmpty() => 'Opišite šta vam treba.',
  ProviderNotListed() => 'Pružalac još nije verifikovan.',
  ServiceNotOffered(:final service) => 'Pružalac ne nudi uslugu „${service.label}“.',
  RequestClosed(:final status) => 'Zahtev je u stanju „${status.label}“ i više se ne menja.',
  NotDelivered() => 'Akcija je moguća samo za isporučen zahtev.',
  NotFound() => 'Zahtev nije pronađen.',
  NotAllowed() => 'Nemate pravo na ovu akciju.',
  WrongApp(app: ClientApp.backoffice) => 'Backoffice je za moderatore. Klijenti i pružaoci koriste mobilnu aplikaciju.',
  WrongApp(app: ClientApp.mobile) => 'Mobilna aplikacija je za klijente i pružaoce. Moderatori koriste backoffice.',
  StaleRequest(:final current) => 'Zahtev je u međuvremenu promenjen; sada je u stanju „${current.label}“.',
  ServerRejected() => 'Akcija trenutno nije moguća. Osvežite ekran i pokušajte ponovo.',
  InvalidCredentials() => 'Pogrešno korisničko ime ili lozinka.',
};

String failureMessage(Object cause) => switch (cause) {
  RepositoryException(failure: RepositoryFailure.unreachable) =>
    'Server nije dostupan. Proverite mrežu i pokušajte ponovo.',
  RepositoryException(failure: RepositoryFailure.sessionExpired) => sessionExpiredMessage,
  RepositoryException(failure: RepositoryFailure.serverError) =>
    'Server trenutno ne odgovara ispravno. Pokušajte ponovo malo kasnije.',
  _ => 'Došlo je do neočekivane greške.',
};

/// Korisnik je poslao formu za prijavu bez korisničkog imena ili lozinke.
const signInIncompleteMessage = 'Unesite korisničko ime i lozinku.';

/// Prijava je istekla posle vremena iz podešavanja servera.
const sessionExpiredMessage = 'Prijava je istekla. Prijavite se ponovo.';

/// Potvrda uspešne akcije nad zahtevom.
String actionDoneMessage(RequestAction action) => switch (action) {
  RequestAction.cancel => 'Zahtev je otkazan.',
  RequestAction.complete => 'Isporuka je potvrđena.',
  RequestAction.revise => 'Zahtev je vraćen na doradu.',
  RequestAction.accept => 'Zahtev je prihvaćen.',
  RequestAction.reject => 'Zahtev je odbijen.',
  RequestAction.close => 'Zahtev je zatvoren kao završen.',
  RequestAction.reopen => 'Zahtev je vraćen u izradu.',
};

// Rad bez mreže (KT3). Poruka uvek razlikuje „nema veze sa serverom“ od „server je odbio“ i navodi razlog.

/// Naziv akcije u rečenici („Server je odbio otkazivanje.“).
String actionNoun(RequestAction action) => switch (action) {
  RequestAction.cancel => 'otkazivanje',
  RequestAction.complete => 'potvrdu isporuke',
  RequestAction.revise => 'vraćanje na doradu',
  RequestAction.accept => 'prihvatanje',
  RequestAction.reject => 'odbijanje',
  RequestAction.close => 'zatvaranje',
  RequestAction.reopen => 'vraćanje u izradu',
};

/// Operacija je sačuvana na telefonu i čeka server.
String actionQueuedMessage(RequestAction action) => switch (action) {
  RequestAction.cancel => 'Otkazivanje je sačuvano na telefonu i šalje se serveru čim bude dostupan.',
  _ => 'Izmena je sačuvana na telefonu i šalje se serveru čim bude dostupan.',
};

/// Zašto je server odbio operaciju iz reda, rečima korisnika.
String rejectionReason(DomainError reason) => switch (reason) {
  StaleRequest(current: RequestStatus.accepted) => 'Pružalac je u međuvremenu prihvatio zahtev.',
  StaleRequest(current: RequestStatus.rejected) => 'Pružalac je u međuvremenu odbio zahtev.',
  StaleRequest(current: RequestStatus.cancelled) => 'Zahtev je u međuvremenu otkazan.',
  _ => domainErrorMessage(reason),
};

/// Naslov odbijanja: šta nije prošlo.
String rejectionTitle(RequestAction action) => 'Server je odbio ${actionNoun(action)}';

/// Stanje veze u zaglavlju.
String connectionLabel(ServerConnection connection) => switch (connection) {
  ServerConnection.online => 'Povezano sa serverom',
  ServerConnection.offline => 'Nema veze sa serverom',
  ServerConnection.unknown => 'Povezivanje…',
};

/// Zašto osvežavanje nije uspelo; poslednji podaci ostaju na ekranu.
String refreshFailureMessage(RepositoryFailure failure) => switch (failure) {
  RepositoryFailure.unreachable => 'Nema veze sa serverom. Prikazani su poslednji sačuvani podaci.',
  RepositoryFailure.serverError => 'Server trenutno ne odgovara ispravno. Prikazani su poslednji sačuvani podaci.',
  RepositoryFailure.sessionExpired => sessionExpiredMessage,
};

/// Oznaka operacije koja čeka slanje, sa razlogom poslednjeg neuspeha.
String pendingLabel(PendingOperation operation) => switch (operation.lastFailure) {
  null => 'Čeka slanje',
  RepositoryFailure.unreachable => 'Čeka slanje · nema veze sa serverom',
  RepositoryFailure.serverError => 'Čeka slanje · server ne odgovara ispravno',
  RepositoryFailure.sessionExpired => 'Čeka slanje · prijavite se ponovo',
};

/// Kratko vreme za „Osveženo u 14:05“ (lokalno vreme uređaja).
String clockTime(DateTime time) {
  final local = time.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(local.hour)}:${two(local.minute)}';
}

/// Datum i vreme za odbijanje i čekanje („8. 12. u 14:05“).
String dateTime(DateTime time) {
  final local = time.toLocal();
  return '${local.day}. ${local.month}. u ${clockTime(local)}';
}

/// Odjava sa neposlatim operacijama: koliko ih čeka.
String pendingOnSignOutMessage(int count) =>
    count == 1 ? '1 otkazivanje još nije poslato serveru.' : '$count otkazivanja još nisu poslata serveru.';

/// Posle odjave sa neposlatim operacijama.
String signedOutWithPendingMessage(int count) =>
    'Odjavljeni ste. ${pendingOnSignOutMessage(count)} Biće poslato kada se ponovo prijavite.';

/// Stanje sistemskih obaveštenja u podešavanjima. Ime kanala daje nativni kôd (plugin).
String notificationStatusMessage(NotificationStatus status) => switch (status.availability) {
  NotificationAvailability.available =>
    'Uključena. Kada server odbije otkazivanje, telefon prikazuje obaveštenje (kanal „${status.channelName}“).',
  NotificationAvailability.denied =>
    'Obaveštenja su isključena. Odbijanja se i dalje vide u aplikaciji; uključuju se ovde ili u podešavanjima '
        'telefona.',
  NotificationAvailability.unsupported =>
    'Obaveštenja nisu dostupna na ovom uređaju. Odbijanja se i dalje vide u aplikaciji.',
};
