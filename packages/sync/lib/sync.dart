/// Rad bez mreže (KT3), zajednički za svakog klijenta koji ga koristi: lokalna baza je izvor podataka za
/// ekran, odgovor servera se upisuje u bazu, a operacija napravljena bez mreže čeka u trajnom redu i šalje se
/// sama, sa ključem, po pravilu ponavljanja iz domena ([RetryPolicy]).
///
/// Paket ne zna za SQLite ni HTTP: lokalna baza je port [LocalRequestsStore], server su portovi
/// [RequestsRepository] i [SessionRepository]. Mobilna aplikacija daje drift i HTTP.
library;

export 'src/local_first_requests.dart';
export 'src/local_first_sessions.dart';
export 'src/memory_store.dart';
