import 'package:api_contract/api_contract.dart';
import 'package:hashlib/hashlib.dart';
import 'package:postgres/postgres.dart' hide Session;
import 'package:relic/relic.dart';

import 'http.dart';
import 'sessions.dart';

/// Operacija primenjena tačno jednom. Telefon bez mreže šalje istu operaciju više puta (red ponavlja dok ne
/// uspe, i posle gašenja aplikacije), a odgovor na neki od pokušaja može da se izgubi. Zato operacija nosi
/// ključ (`Idempotency-Key`) koji je klijent napravio kada ju je upisao u red:
///
/// - prvi zahtev sa ključem zauzme ključ, izvrši se i sačuva odgovor;
/// - isti ključ i isto telo: sačuvan odgovor, sa zaglavljem `Idempotent-Replayed`, bez novog efekta;
/// - isti ključ, drugo telo ili putanja: 422 `idempotency-key-reused`;
/// - isti ključ dok se prvi još izvršava: 409 `idempotency-key-in-use` (klijent pokušava ponovo);
/// - odgovor 5xx se ne pamti, pa ponovni pokušaj zaista ponovo pokušava;
/// - ključ važi za jednog korisnika i pamti se [keepFor] (24 h).
///
/// Zahtev bez ključa prolazi kao i ranije (backoffice i javni katalog ga ne šalju).
final class IdempotencyKeys {
  IdempotencyKeys(
    this._database, {
    DateTime Function()? now,
    this.keepFor = const Duration(hours: 24),
    this.abandonedAfter = const Duration(seconds: 60),
  }) : _now = now ?? DateTime.now;

  final Pool<void> _database;
  final DateTime Function() _now;

  /// Koliko dugo server pamti ključ i odgovor.
  final Duration keepFor;

  /// Ključ koji je zauzet, a odgovor nikad nije upisan (server je pao usred obrade), posle ovoliko se ponovo
  /// sme zauzeti.
  final Duration abandonedAfter;

  /// Omotač za handler koji menja podatke; ide unutar `signedIn`, jer je ključ vezan za korisnika.
  Handler once(Handler handler) => (Request request) async {
    final key = request.headers[ApiHeaders.idempotencyKey]?.firstOrNull;
    if (key == null) return handler(request);
    if (key.isEmpty || key.length > 255) return badRequest('Idempotency-Key ima od 1 do 255 znakova');
    final body = await request.readAsString(maxLength: maxBodyBytes);
    final fingerprint = sha256.string('${request.method.value} ${request.url.path}\n$body').hex();
    final user = currentSession.get(request).user.id.value;
    final now = _now();
    await _database.execute(
      Sql.named('DELETE FROM idempotency_keys WHERE created_at < @before'),
      parameters: {'before': now.subtract(keepFor)},
    );
    final claimed = await _database.execute(
      Sql.named('''
        INSERT INTO idempotency_keys AS saved (user_id, key, fingerprint, created_at)
        VALUES (@user, @key, @fingerprint, @now)
        ON CONFLICT (user_id, key) DO UPDATE SET created_at = @now
          WHERE saved.status IS NULL AND saved.fingerprint = @fingerprint AND saved.created_at < @abandoned
      '''),
      parameters: {
        'user': user,
        'key': key,
        'fingerprint': fingerprint,
        'now': now,
        'abandoned': now.subtract(abandonedAfter),
      },
    );
    if (claimed.affectedRows == 0) return _earlier(user, key, fingerprint);
    try {
      // Telo je već pročitano zbog otiska; handler dobija isti zahtev sa istim telom.
      final rewound = request.copyWith(body: Body.fromString(body, mimeType: request.mimeType));
      final result = await handler(rewound);
      if (result is! Response) {
        await _forget(user, key);
        return result;
      }
      final text = await result.readAsString();
      if (result.statusCode >= 500) {
        await _forget(user, key);
      } else {
        await _database.execute(
          Sql.named(
            'UPDATE idempotency_keys SET status = @status, media_type = @type, body = @body '
            'WHERE user_id = @user AND key = @key',
          ),
          parameters: {
            'status': result.statusCode,
            'type': result.mimeType?.toHeaderValue(),
            'body': text,
            'user': user,
            'key': key,
          },
        );
      }
      return result.copyWith(body: Body.fromString(text, mimeType: result.mimeType));
    } catch (_) {
      await _forget(user, key);
      rethrow;
    }
  };

  Future<Response> _earlier(String user, String key, String fingerprint) async {
    final rows = await _database.execute(
      Sql.named(
        'SELECT fingerprint, status, media_type, body FROM idempotency_keys WHERE user_id = @user AND key = @key',
      ),
      parameters: {'user': user, 'key': key},
    );
    final [saved, status, type, body] = rows.single;
    if (saved != fingerprint) return problemResponse(keyReused);
    if (status is! int || body is! String) return problemResponse(keyInUse);
    return Response(
      status,
      body: Body.fromString(body, mimeType: type is String ? MimeType.parse(type) : null),
      headers: Headers.build((headers) => headers[ApiHeaders.idempotentReplayed] = ['true']),
    );
  }

  Future<void> _forget(String user, String key) => _database.execute(
    Sql.named('DELETE FROM idempotency_keys WHERE user_id = @user AND key = @key'),
    parameters: {'user': user, 'key': key},
  );
}

const keyReused = ProblemDto(
  status: 422,
  code: ErrorCodes.idempotencyKeyReused,
  title: 'Idempotency-Key was used for another request',
);

const keyInUse = ProblemDto(
  status: 409,
  code: ErrorCodes.idempotencyKeyInUse,
  title: 'A request with this Idempotency-Key is still running',
);
