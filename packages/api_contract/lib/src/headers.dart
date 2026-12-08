/// Zaglavlja koja dogovaraju klijent i server, a nisu standardna HTTP zaglavlja.
abstract final class ApiHeaders {
  /// Ključ operacije. Klijent ga pravi kada operaciju upiše u red i šalje ga uz svaki pokušaj; server za isti
  /// ključ i isto telo vraća sačuvan odgovor i ne pravi novi efekat, a isti ključ sa drugim telom odbija.
  static const idempotencyKey = 'Idempotency-Key';

  /// Server je odgovor vratio iz sačuvanog: operacija je već bila primenjena ranije.
  static const idempotentReplayed = 'Idempotent-Replayed';
}
