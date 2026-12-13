// Lažni server i prijava za testove reda i prijave bez mreže (local_first_test.dart).
import 'package:domain/domain.dart';

final createdAt = DateTime.utc(2026, 12, 8, 10);

const sava = User(id: UserId('c-sava'), name: 'Sava', role: Role.client);
const mila = User(id: UserId('c-mila'), name: 'Mila', role: Role.client);
const marko = User(id: UserId('p-marko'), name: 'Marko', role: Role.provider);

const markoProfile = Provider(
  id: ProviderId('p-marko'),
  name: 'Marko Miks',
  verified: true,
  genres: [Genre.hipHop],
  services: [ServiceType.mixing],
  priceFrom: 80,
  capacity: 6,
);

CollaborationRequest request(String id, {RequestStatus status = RequestStatus.sent, String client = 'c-sava'}) =>
    CollaborationRequest(
      id: RequestId(id),
      clientId: ClientId(client),
      providerId: markoProfile.id,
      service: ServiceType.mixing,
      note: 'Miks',
      status: status,
      createdAt: createdAt,
    );

/// Lažni server: pravilo sukoba iz domena (`resolveAction`) i ključ operacije kao pravi server.
final class FakeServer implements RequestsRepository, ProvidersRepository {
  FakeServer(List<CollaborationRequest> requests, {this.session = sava}) : stored = [...requests];

  final List<CollaborationRequest> stored;
  User session;
  var online = true;
  var expired = false;

  /// Server primeni operaciju, ali se odgovor izgubi na putu (telefon izgubi signal).
  var loseNextAnswer = false;

  /// Ključevi svih pokušaja slanja, redom.
  final keys = <String?>[];
  final _answers = <String, Result<CollaborationRequest>>{};

  /// Koliko je puta operacija zaista primenjena (efekat).
  var effects = 0;

  void _check() {
    if (!online) throw const RepositoryException('Nema mreže');
    if (expired) throw const RepositoryException('Istekla', failure: RepositoryFailure.sessionExpired);
  }

  void change(String id, RequestStatus status) {
    final index = stored.indexWhere((r) => r.id.value == id);
    stored[index] = stored[index].copyWith(status: status);
  }

  RequestStatus statusOf(String id) => stored.firstWhere((r) => r.id.value == id).status;

  @override
  Future<RequestPage> requests({RequestStatus? status, int offset = 0, int limit = 50}) async {
    _check();
    final visible = [
      for (final r in stored)
        if (AccessPolicy.canView(session, r)) r,
    ];
    return RequestPage(items: visible, total: visible.length);
  }

  @override
  Future<Result<CollaborationRequest>> apply(
    RequestAction action,
    RequestId id, {
    required RequestStatus from,
    String? idempotencyKey,
  }) async {
    _check();
    keys.add(idempotencyKey);
    if (_answers[idempotencyKey] case final saved?) return saved;
    final index = stored.indexWhere((r) => r.id == id);
    final result = resolveAction(action, stored[index], seen: from, by: session);
    if (result case Success(:final value) when value.status != stored[index].status) {
      stored[index] = value;
      effects++;
    }
    if (idempotencyKey != null) _answers[idempotencyKey] = result;
    if (loseNextAnswer) {
      loseNextAnswer = false;
      throw const RepositoryException('Odgovor se izgubio');
    }
    return result;
  }

  @override
  Future<List<CatalogEntry>> catalog() async {
    _check();
    return [CatalogEntry(provider: markoProfile, freeSlots: freeSlots(markoProfile, stored))];
  }

  @override
  Future<CatalogEntry?> entry(ProviderId id) async => null;

  @override
  Future<CollaborationRequest?> getById(RequestId id) async => null;

  @override
  Future<Result<CollaborationRequest>> create(NewRequest draft) => throw UnimplementedError();
}

/// Lažna prijava na serveru.
final class FakeSessions implements SessionRepository {
  User? user;
  var online = true;
  var signOuts = 0;

  @override
  Future<Result<User>> signIn({required String username, required String password, required ClientApp app}) async {
    if (!online) throw const RepositoryException('Nema mreže');
    user = username == 'klijent2' ? mila : sava;
    return Success(user!);
  }

  @override
  Future<User?> current() async {
    if (!online) throw const RepositoryException('Nema mreže');
    return user;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    user = null;
  }

  @override
  Stream<void> get expirations => const Stream.empty();
}
