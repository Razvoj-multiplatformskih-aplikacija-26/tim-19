import 'package:drift/drift.dart';
import 'package:domain/domain.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'local_database.g.dart';

// Lokalna baza mobilne aplikacije (SQLite preko drift-a). Ekrani zahteva čitaju samo nju.
// Sve tabele osim SavedUsers su po korisniku (user_id), pa drugi nalog na istom telefonu ne vidi tuđe.

/// Korisnik poslednje prijave (jedan red), da se aplikacija bez mreže otvori prijavljena.
class SavedUsers extends Table {
  IntColumn get slot => integer().withDefault(const Constant(0))();
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get role => text()();

  @override
  Set<Column<Object>> get primaryKey => {slot};
}

/// Zahtevi sa servera, iz poslednjeg osvežavanja ili odgovora na akciju.
class CachedRequests extends Table {
  TextColumn get userId => text()();
  TextColumn get id => text()();
  TextColumn get clientId => text()();
  TextColumn get providerId => text()();
  TextColumn get service => text()();
  TextColumn get note => text()();
  TextColumn get status => text()();
  IntColumn get revisions => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {userId, id};
}

/// Pružaoci iz zahteva (ime na listi i detalju).
class CachedProviders extends Table {
  TextColumn get userId => text()();
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get verified => boolean()();
  TextColumn get genres => text()();
  TextColumn get services => text()();
  IntColumn get priceFrom => integer()();
  IntColumn get capacity => integer()();
  TextColumn get bio => text()();

  @override
  Set<Column<Object>> get primaryKey => {userId, id};
}

/// Imena klijenata (samo pružalac ih vidi).
class CachedClients extends Table {
  TextColumn get userId => text()();
  TextColumn get id => text()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {userId, id};
}

/// Vreme poslednjeg uspešnog osvežavanja, po korisniku.
@DataClassName('RefreshRow')
class Refreshes extends Table {
  TextColumn get userId => text()();
  DateTimeColumn get refreshedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {userId};
}

/// Trajni red operacija napravljenih na uređaju. Ključ (`key`) nastaje pri upisu i šalje se uz svaki pokušaj.
@DataClassName('PendingOperationRow')
class PendingOperations extends Table {
  TextColumn get key => text()();
  TextColumn get userId => text()();
  TextColumn get requestId => text()();
  TextColumn get action => text()();
  TextColumn get seen => text()();
  DateTimeColumn get recordedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Operacije koje je server odbio, dok ih korisnik ne potvrdi. Razlog je greška iz domena zapisana kao
/// `problem+json` (isti prevod kao na mreži, `api_mapping`).
@DataClassName('RejectedOperationRow')
class RejectedOperations extends Table {
  TextColumn get key => text()();
  TextColumn get userId => text()();
  TextColumn get requestId => text()();
  TextColumn get action => text()();
  TextColumn get reason => text()();
  DateTimeColumn get recordedAt => dateTime()();
  DateTimeColumn get rejectedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    SavedUsers,
    CachedRequests,
    CachedProviders,
    CachedClients,
    Refreshes,
    PendingOperations,
    RejectedOperations,
  ],
)
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  /// Baza u folderu aplikacije na uređaju (`soundconnect.sqlite`).
  factory LocalDatabase.onDevice() => LocalDatabase(driftDatabase(name: 'soundconnect'));

  @override
  int get schemaVersion => 1;

  /// Korisnik poslednje prijave, da se aplikacija bez mreže otvori prijavljena.
  Future<User?> savedUser() async {
    final row = await select(savedUsers).getSingleOrNull();
    if (row == null) return null;
    return User(id: UserId(row.id), name: row.name, role: Role.values.byName(row.role));
  }

  /// Uvek jedan red: prijava drugog korisnika zamenjuje prethodnog.
  Future<void> saveUser(User user) => transaction(() async {
    await delete(savedUsers).go();
    await into(savedUsers).insert(SavedUsersCompanion.insert(id: user.id.value, name: user.name, role: user.role.name));
  });

  Future<void> forgetUser() => delete(savedUsers).go();

  /// Odjava ili istek prijave: briše podatke prijave korisnika [user] (zahteve, imena, vreme osvežavanja).
  /// Neposlate operacije i nepotvrđena odbijanja ostaju za istog korisnika.
  Future<void> clearSession(UserId user) => transaction(() async {
    final id = user.value;
    await (delete(cachedRequests)..where((r) => r.userId.equals(id))).go();
    await (delete(cachedProviders)..where((p) => p.userId.equals(id))).go();
    await (delete(cachedClients)..where((c) => c.userId.equals(id))).go();
    await (delete(refreshes)..where((r) => r.userId.equals(id))).go();
  });
}
