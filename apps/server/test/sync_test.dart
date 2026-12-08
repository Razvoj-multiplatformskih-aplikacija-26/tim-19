@Tags(['db'])
library;

import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:server/server.dart';
import 'package:test/test.dart';

import 'support.dart';

// KT3: operacija sa telefona bez mreže stiže kasnije i možda više puta. Pravilo sukoba je u domenu
// (`resolveAction`, prva izmena koja stigne važi), a „tačno jednom“ obezbeđuje ključ operacije (idempotency.dart).
// Početni podaci: klijent1 (c-sava) ima poslate zahteve r-1, r-21, r-22, r-23 kod pruzalac1 (p-marko).

late Pool<void> database;
late TestServer server;
late Map<String, String> sava;
late Map<String, String> mila;
late Map<String, String> marko;
late Map<String, String> kosta;

Future<http.Response> act(
  String path,
  Map<String, String> headers, {
  String from = RequestStatusDto.sent,
  String? key,
}) => http.post(
  server.uri(path),
  headers: {...headers, ApiHeaders.idempotencyKey: ?key},
  body: jsonEncode(ActionDto(from: from).toJson()),
);

Future<String> statusOf(String id) async =>
    (await database.execute(Sql.named('SELECT status FROM requests WHERE id = @id'), parameters: {'id': id})).single[0]!
        as String;

Future<int> count(String sql) async => (await database.execute(sql)).single[0]! as int;

void main() {
  setUpAll(() async {
    database = await freshTestDatabase('soundconnect_test_sync');
    await seedDemoData(database, now: DateTime.now(), demoPassword: demoPassword);
    server = await TestServer.start(database);
    sava = bearer(await server.tokenOf('klijent1'));
    mila = bearer(await server.tokenOf('klijent2'));
    marko = bearer(await server.tokenOf('pruzalac1'));
    kosta = bearer(await server.tokenOf('moderator1', app: AppDto.backoffice));
  });

  tearDownAll(() async {
    await server.close();
    await database.close();
  });

  group('sukob: prva izmena koja stigne važi', () {
    test('pružalac prihvati, pa stigne otkazivanje sa telefona: odbijeno, važi prihvatanje', () async {
      expect((await act(ApiPaths.acceptance('r-21'), marko)).statusCode, 200);
      final late = await act(ApiPaths.cancellation('r-21'), sava, key: 'otkaz-r-21');
      expect(late.statusCode, 409, reason: late.body);
      expect([codeOf(late), bodyOf(late)['state']], [ErrorCodes.staleRequest, RequestStatusDto.accepted]);
      expect(await statusOf('r-21'), 'accepted');
    });

    test('otkazivanje stigne prvo, pa pružaočevo prihvatanje: odbijeno, važi otkazivanje', () async {
      expect((await act(ApiPaths.cancellation('r-22'), sava, key: 'otkaz-r-22')).statusCode, 200);
      final late = await act(ApiPaths.acceptance('r-22'), marko);
      expect([late.statusCode, codeOf(late), bodyOf(late)['state']], [409, ErrorCodes.staleRequest, 'cancelled']);
      expect(await statusOf('r-22'), 'cancelled');
    });
  });

  group('ista namera', () {
    test('moderator otkaže, pa stigne klijentovo otkazivanje: uspeh, stanje otkazan, bez nove izmene', () async {
      expect((await act(ApiPaths.cancellation('r-23'), kosta)).statusCode, 200);
      final before = await database.execute("SELECT updated_at FROM requests WHERE id = 'r-23'");
      final same = await act(ApiPaths.cancellation('r-23'), sava, key: 'otkaz-r-23');
      expect([same.statusCode, bodyOf(same)['status']], [200, RequestStatusDto.cancelled], reason: same.body);
      final after = await database.execute("SELECT updated_at FROM requests WHERE id = 'r-23'");
      expect(after.single[0], before.single[0]);
    });

    test('tuđe otkazivanje nije ista namera: klijent2 i dalje ne sme', () async {
      final answer = await act(ApiPaths.cancellation('r-23'), mila);
      expect([answer.statusCode, codeOf(answer)], [403, ErrorCodes.notAllowed]);
    });
  });

  group('ključ operacije (Idempotency-Key)', () {
    test('isti ključ i isto telo: isti odgovor, a efekat i zapis samo jednom', () async {
      final keysBefore = await count('SELECT count(*)::int FROM idempotency_keys');
      final first = await act(ApiPaths.cancellation('r-1'), sava, key: 'otkaz-r-1');
      final again = await act(ApiPaths.cancellation('r-1'), sava, key: 'otkaz-r-1');
      expect([first.statusCode, again.statusCode], [200, 200]);
      expect(again.body, first.body);
      expect(again.headers[ApiHeaders.idempotentReplayed.toLowerCase()], 'true');
      expect(first.headers[ApiHeaders.idempotentReplayed.toLowerCase()], isNull);
      expect(await count('SELECT count(*)::int FROM idempotency_keys'), keysBefore + 1);
    });

    test('isti ključ za nov zahtev: jedan zapis u bazi, oba odgovora nose isti zahtev', () async {
      final requestsBefore = await count('SELECT count(*)::int FROM requests');
      Future<http.Response> create() => http.post(
        server.uri(ApiPaths.requests),
        headers: {...mila, ApiHeaders.idempotencyKey: 'novi-zahtev-1'},
        body: jsonEncode(
          const NewRequestDto(providerId: 'p-jelena', service: ServiceDto.vocals, note: 'Vokal za most.').toJson(),
        ),
      );
      final first = await create();
      final again = await create();
      expect([first.statusCode, again.statusCode], [201, 201], reason: '${first.body} ${again.body}');
      expect(bodyOf(again)['id'], bodyOf(first)['id']);
      expect(await count('SELECT count(*)::int FROM requests'), requestsBefore + 1);
    });

    test('odbijanje se takođe pamti: ponovljeni pokušaj dobija isto odbijanje', () async {
      final first = await act(ApiPaths.cancellation('r-21'), sava, key: 'otkaz-r-21');
      expect([first.statusCode, codeOf(first)], [409, ErrorCodes.staleRequest]);
      expect(first.headers[ApiHeaders.idempotentReplayed.toLowerCase()], 'true');
    });

    test('isti ključ sa drugim telom: 422 idempotency-key-reused, bez efekta', () async {
      final other = await act(ApiPaths.cancellation('r-1'), sava, from: RequestStatusDto.accepted, key: 'otkaz-r-1');
      expect([other.statusCode, codeOf(other)], [422, ErrorCodes.idempotencyKeyReused]);
    });

    test('ključ je vezan za korisnika: isti ključ drugog korisnika je nova operacija', () async {
      final answer = await act(ApiPaths.cancellation('r-1'), mila, key: 'otkaz-r-1');
      expect([answer.statusCode, codeOf(answer)], [403, ErrorCodes.notAllowed]);
    });

    test('operacija sa istim ključem se još izvršava: 409 idempotency-key-in-use', () async {
      expect((await act(ApiPaths.cancellation('r-1'), sava, key: 'u-toku')).statusCode, 200);
      // Kao da je prvi pokušaj zauzeo ključ, a odgovor još nije upisan.
      await database.execute("UPDATE idempotency_keys SET status = NULL, body = NULL WHERE key = 'u-toku'");
      final running = await act(ApiPaths.cancellation('r-1'), sava, key: 'u-toku');
      expect([running.statusCode, codeOf(running)], [409, ErrorCodes.idempotencyKeyInUse]);
    });

    test('ključ stariji od 24 h se zaboravlja', () async {
      await database.execute(
        "UPDATE idempotency_keys SET created_at = now() - interval '25 hours' WHERE key = 'otkaz-r-1'",
      );
      final answer = await act(ApiPaths.cancellation('r-1'), sava, key: 'posle-24h');
      expect(answer.statusCode, 200, reason: answer.body);
      expect(await count("SELECT count(*)::int FROM idempotency_keys WHERE key = 'otkaz-r-1'"), 0);
    });

    test('ključ duži od 255 znakova je 400', () async {
      final answer = await act(ApiPaths.cancellation('r-1'), sava, key: 'k' * 256);
      expect([answer.statusCode, codeOf(answer)], [400, ErrorCodes.badRequest]);
    });
  });
}
