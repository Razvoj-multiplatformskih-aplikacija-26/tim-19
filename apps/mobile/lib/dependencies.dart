import 'package:api_client/api_client.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';

import 'data/fake_sessions.dart';
import 'data/in_memory_backend.dart';
import 'data/local/local_database.dart';
import 'data/local_first_requests.dart';
import 'data/local_first_sessions.dart';
import 'data/seed.dart';

/// Jedino mesto koje bira implementaciju portova. Ekrani i Bloc-ovi vide samo portove, pa ne znaju da li
/// podaci dolaze sa servera ili iz lažne implementacije, ni da li je mreža tu.
final class AppDependencies {
  const AppDependencies({
    required this.sessions,
    required this.requests,
    required this.providers,
    required this.clients,
    required this.database,
    this.notifications = const NoDeviceNotifications(),
    this.fake,
    this.fakeSessions,
  });

  /// Server, preko zajedničkog `api_client`-a; token u bezbednom skladištu platforme ([tokens]). Zahtevi i
  /// prijava idu kroz lokalnu bazu ([database], SQLite), pa aplikacija radi i bez mreže.
  factory AppDependencies.server({
    required Uri baseUri,
    required TokenStore tokens,
    LocalDatabase? database,
    DeviceNotifications notifications = const NoDeviceNotifications(),
  }) {
    final api = ApiClient(baseUri: baseUri, tokens: tokens);
    final local = database ?? LocalDatabase.onDevice();
    return AppDependencies(
      sessions: LocalFirstSessions(remote: HttpSessionRepository(api), database: local),
      requests: HttpRequestsRepository(api),
      providers: HttpProvidersRepository(api),
      clients: HttpClientsRepository(api),
      database: local,
      notifications: notifications,
    );
  }

  /// Lažni server u memoriji (testovi, demo bez servera); lokalna baza je ista, SQLite u memoriji
  /// ([database] deli test koji simulira ponovno pokretanje). [signedIn] je sačuvana prijava pri pokretanju.
  factory AppDependencies.fake({
    Duration latency = const Duration(milliseconds: 700),
    User? signedIn = meUser,
    LocalDatabase? database,
    DeviceNotifications notifications = const NoDeviceNotifications(),
  }) {
    final backend = InMemoryBackend(latency: latency);
    final sessions = FakeSessions(backend, signedIn: signedIn);
    // Svaki lažni režim ima svoju bazu u memoriji (u testovima više njih, jedna za drugom).
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final local = database ?? LocalDatabase(NativeDatabase.memory());
    return AppDependencies(
      sessions: LocalFirstSessions(remote: sessions, database: local),
      requests: backend,
      providers: backend,
      clients: backend,
      database: local,
      notifications: notifications,
      fake: backend,
      fakeSessions: sessions,
    );
  }

  final SessionRepository sessions;
  final RequestsRepository requests;
  final ProvidersRepository providers;
  final ClientsRepository clients;

  /// Lokalna baza: izvor podataka za ekrane zahteva i trajni red operacija.
  final LocalDatabase database;

  /// Sistemska obaveštenja: sopstveni plugin na Android-u, bez implementacije na Windows-u.
  final DeviceNotifications notifications;

  /// Prekidači za demo grešaka; `null` kada port nije lažan.
  final InMemoryBackend? fake;
  final FakeSessions? fakeSessions;

  /// Zahtevi prijavljenog korisnika iz lokalne baze, sa redom operacija; jedan po prijavi.
  LocalFirstRequests feedFor(User user) =>
      LocalFirstRequests(database: database, requests: requests, providers: providers, clients: clients, user: user);
}
