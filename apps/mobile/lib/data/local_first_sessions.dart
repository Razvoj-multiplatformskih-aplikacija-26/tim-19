import 'package:domain/domain.dart';

import 'local/local_database.dart';

/// Prijava koja radi i bez mreže, preko servera ([remote]) i lokalne baze ([database]).
///
/// - Aplikacija pokrenuta bez mreže otvara se sa korisnikom poslednje prijave (token je u bezbednom
///   skladištu platforme, korisnik u lokalnoj bazi); server proverava prijavu čim bude dostupan.
/// - Odjava i istek prijave (i bez mreže) brišu podatke te prijave sa uređaja: zahteve, imena i vreme
///   osvežavanja. Neposlate operacije i nepotvrđena odbijanja ostaju vezani za istog korisnika i šalju se
///   kada se on ponovo prijavi; drugi korisnik ih ne vidi i red ih ne šalje u njegovo ime.
final class LocalFirstSessions implements SessionRepository {
  LocalFirstSessions({required this.remote, required this.database});

  final SessionRepository remote;
  final LocalDatabase database;

  @override
  Future<Result<User>> signIn({required String username, required String password, required ClientApp app}) async {
    final result = await remote.signIn(username: username, password: password, app: app);
    if (result case Success(value: final user)) {
      // Prijava drugog korisnika na istom uređaju: podaci prethodne prijave ne ostaju.
      if (await database.savedUser() case final previous? when previous.id != user.id) {
        await database.clearSession(previous.id);
      }
      await database.saveUser(user);
    }
    return result;
  }

  @override
  Future<User?> current() async {
    try {
      final user = await remote.current();
      if (user == null) {
        await _forget();
        return null;
      }
      await database.saveUser(user);
      return user;
    } on RepositoryException catch (error) {
      // Server nije dostupan ili ne odgovara kako treba: radi se sa poslednjom prijavom.
      if (error.failure == RepositoryFailure.sessionExpired) {
        await _forget();
        return null;
      }
      return database.savedUser();
    }
  }

  @override
  Future<void> signOut() async {
    await _forget();
    // Token briše i kada server nije dostupan (vidi HttpSessionRepository.signOut).
    await remote.signOut();
  }

  @override
  Stream<void> get expirations => remote.expirations;

  Future<void> _forget() async {
    if (await database.savedUser() case final user?) await database.clearSession(user.id);
    await database.forgetUser();
  }
}
