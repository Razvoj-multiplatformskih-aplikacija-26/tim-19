# SoundConnect

Projekat iz predmeta Razvoj multiplatformskih aplikacija.

## Tim

| Ime i prezime   | Broj indeksa | GitHub nalog                                     |
| --------------- | ------------ | ------------------------------------------------ |
| Sava Radošević  | 80/24 SI     | [@sv1xy](https://github.com/sv1xy)               |
| Kosta Baštić    | 138/24 SI    | [@Kosta-Bastic](https://github.com/Kosta-Bastic) |

## Opis sistema

SoundConnect je platforma za saradnju u muzičkoj produkciji. Pružaoci usluga (producenti, audio inženjeri i vokalisti), verifikovani od strane moderatora, objavljuju ponude za miks, mastering, vokale ili beatove, a klijenti (umetnici i drugi producenti) šalju zahteve za saradnju i prate ih do isporuke. Moderatori iz backoffice aplikacije verifikuju profile, pregledaju sve zahteve i rešavaju sporove oko isporuke. Katalog pružalaca usluga javno je dostupan na vebu.

Sistem se sastoji od četiri dela koja dele isti domenski kod napisan u Dartu: mobilne aplikacije za klijente i pružaoce usluga, backoffice aplikacije za moderatore, servera koji čuva podatke i sprovodi pravila i javnog veba koji prikazuje sadržaj dostupan pretraživačima.

## Zahtevi za temu

### Uloge

Sistem ima tri uloge sa različitim ovlašćenjima: klijent, pružalac usluga i moderator. Klijent pregleda katalog, šalje zahteve za saradnju i upravlja samo svojim zahtevima. Pružalac usluga objavljuje ponudu i prihvata, odbija ili isporučuje zahteve upućene njemu. Moderator je osoblje: verifikuje profile pružalaca, ima uvid u sve zahteve i može da menja njihovo stanje (otkazuje zahteve i rešava sporove oko isporuke).

### Stanja

Glavni pojam sistema je zahtev za saradnju i on prolazi kroz najmanje četiri stanja: poslat (klijent je poslao zahtev), prihvaćen (pružalac je prihvatio zahtev), u izradi (pružalac radi na isporuci), isporučen (pružalac je isporučio rezultat) i završen (klijent je potvrdio isporuku). Zahtev može biti i odbijen (pružalac ga je odbio) ili otkazan (klijent ili moderator su ga otkazali).

### Pravila

Klijent može da otkaže zahtev samo dok ga pružalac nije prihvatio. Zahtev ima najviše dve revizije, odnosno klijent može najviše dva puta da vrati isporučen zahtev na doradu. Pružalac ima ograničen broj slobodnih mesta (npr. tri), a zahtev zauzima mesto dok nije završen, odbijen ili otkazan. Ovo pravilo zavisi od zahteva drugih klijenata, pa o njemu konačno odlučuje server: kada dva klijenta istovremeno pošalju zahtev za poslednje slobodno mesto, server prihvata samo jedan. Pružalac se prikazuje u javnom katalogu tek kada ga moderator verifikuje.

Moderator može da otkaže svaki zahtev koji nije završen, odbijen ili otkazan, i da isporučen zahtev označi kao završen ili ga vrati u izradu. Završen, odbijen i otkazan zahtev ne mogu više da menjaju stanje.

### Rad bez mreže

Klijent može bez mreže da otkaže poslat zahtev, a pružalac da ga prihvati ili odbije. Izmena se čuva lokalno i sinhronizuje sa serverom kada se veza ponovo uspostavi; važi izmena koja prva stigne, pa server odbija otkazivanje ako je pružalac u međuvremenu prihvatio zahtev, i obrnuto.

### Posao za osoblje

Moderatori rade sa većim brojem zapisa, što zahteva veći ekran. Backoffice aplikacija na desktopu prikazuje tabelu svih zahteva i profila, sa filtriranjem i pretragom, i red čekanja za verifikaciju profila. Iz tabele moderator menja stanje zahteva: otkazuje zahtev, zatvara isporučen zahtev kao završen ili ga vraća na doradu.

### Javni sadržaj

Deo podataka dostupan je svima, bez prijave, i ima smisla za pretraživače: javni katalog verifikovanih pružalaca usluga i stranice njihovih profila (žanrovi, usluge, cena od, slobodna mesta, linkovi ka primerima).

## Delovi sistema

| Deo                | Korisnici                     | Tehnologija       | Platforme    |
| ------------------ | ----------------------------- | ----------------- | ------------ |
| Mobilna aplikacija | klijenti, pružaoci usluga     | Flutter           | Android, Windows |
| Backoffice         | moderatori                    | Flutter           | Windows, veb |
| Javni veb          | svi posetioci                 | Jaspr             | pregledač    |
| Server             | ostali delovi sistema         | Relic, PostgreSQL | Linux        |
| Domenski paket     | svi delovi sistema            | Dart              | sve          |

Svi delovi koriste isti domenski paket, u kome su model i pravila. Server čuva podatke i ponovo proverava svako pravilo.

```mermaid
flowchart LR
  M[Mobilna aplikacija] --> S[Server]
  B[Backoffice] --> S
  W[Javni veb] --> S
  S --> DB[(PostgreSQL)]
```

## Stanje projekta

KT3: mobilna aplikacija radi i bez mreže. Zahtevi su u lokalnoj bazi (SQLite), otkazivanje (klijent) i prihvatanje ili odbijanje (pružalac) bez mreže ulaze u trajni red i šalju se sami, tačno jednom, a server odlučuje o sukobu dva uređaja po pravilu zapisanom u [docs/sinhronizacija.md](docs/sinhronizacija.md). Sopstveni plugin (`plugins/notifications`, Kotlin i Pigeon) javlja odbijenu operaciju sistemskim obaveštenjem. Backoffice radi samo uz mrežu i kaže kada je nema. Javni veb dolazi u KT4.

KT2: server i baza su izvor istine za oba klijenta, sa prijavom i ulogama; isti domenski paket proverava pravila na telefonu, na desktopu, u pregledaču i na serveru.

| Folder | Šta je |
| --- | --- |
| `packages/domain` | čist Dart: model, stanja (`RequestStatus`), `canTransition`, pravila (`rules.dart`), prava (`access_policy.dart`), akcije i portovi |
| `packages/api_contract` | ugovor klijenata i servera: putanje, DTO-i, kodovi grešaka, `problem+json`; bez domena, Flutter-a i `dart:io` |
| `packages/api_mapping` | jedino mesto prevoda domen ↔ ugovor, u oba smera i za greške |
| `packages/api_client` | HTTP implementacija portova, ista za mobilnu i backoffice, na VM-u i u pregledaču |
| `packages/blocs` | čist Dart: `SessionBloc`, `LoginFormBloc`, `RequestsBloc`, `CatalogBloc`, `NewRequestBloc`, `AdminRequestsBloc` |
| `packages/ui` | tema, font Inter, srpski nazivi i poruke grešaka, forma za prijavu, zajednički widget-i |
| `apps/server` | Relic 1.2.0 i PostgreSQL; dbmate migracije, početni podaci, prijava (JWT, Argon2id) |
| `apps/mobile` | Flutter za Android i Windows, uloge klijent i pružalac; rad bez mreže u `lib/data/`: lokalna baza (drift), red operacija (`local_first_requests.dart`, port `MyRequestsFeed` iz domena), prijava bez mreže |
| `plugins/notifications` | sopstveni plugin: sistemska obaveštenja na Android-u (Kotlin, Pigeon), adapter za port `DeviceNotifications` |
| `docs/sinhronizacija.md` | pravila ponavljanja, sukoba i odbijanja |
| `apps/backoffice` | Flutter za Windows i veb, uloga moderator |

Pravila su u `packages/domain/lib/src/rules.dart` (konstante `maxRevisions`, `maxNoteLength`, `defaultCapacity` na vrhu), a prava (ko sme u koju aplikaciju, koji zapis vidi, koju akciju pokreće) u `packages/domain/lib/src/access_policy.dart`.

## Rad bez mreže (KT3)

### Izbor klijenta: mobilna

Bez mreže radi **mobilna aplikacija**. Klijent (umetnik) telefon nosi sa sobom, u studio u podrumu, u prevoz i na nastup, gde veze često nema, a baš tada hoće da pogleda svoje zahteve i da otkaže poslat zahtev dok ga pružalac nije prihvatio. Pružalac (producent, tonac) je isto tako u studiju i na snimanju, i sa telefona prihvata ili odbija zahteve upućene njemu. Bez veze se ostaje od nekoliko minuta (prevoz, podrum studija) do nekoliko sati (snimanje, nastup, put na svirku); za to vreme korisnik mora da vidi svoje zahteve sa poslednjim stanjem i vremenom osvežavanja i da napravi svoju izmenu, a ona stiže na server kada se veza vrati.

Isti zahtev menjaju najviše tri uređaja: telefon klijenta, telefon pružaoca i računar moderatora u backoffice-u. Svaki korisnik obično ima jedan telefon. Zato sukob ima smisla: klijent otkazuje bez mreže dok pružalac prihvata.

Backoffice nije izabran: moderatori rade iz kancelarije uz stalnu vezu, a njihove odluke (verifikacija, sporovi, zatvaranje) ionako traže server. Backoffice na Windows-u i u pregledaču zato radi samo uz mrežu i kaže kada je nema.

| Šta | Izbor | Odbačeno |
| --- | --- | --- |
| Ekrani bez mreže | Moji zahtevi i detalj zahteva, samo iz lokalne baze | katalog i nov zahtev: o slobodnim mestima odlučuje server, keširan katalog bi lagao |
| Operacije bez mreže | otkazivanje poslatog zahteva (klijent), prihvatanje i odbijanje (pružalac); nijedna ne zauzima novo mesto, jer poslat zahtev već drži mesto kod pružaoca | slanje zahteva bez mreže: zauzima mesto o kome odlučuje server; potvrda isporuke i revizija: revizija troši jednu od tri, pa traži server |
| Šta je na uređaju | zahtevi koje korisnik sme da vidi (do 200 najnovijih), korisnik prijave, vreme osvežavanja, red operacija, neviđena odbijanja; SQLite (drift) | JSON odgovora u datoteci: nema upita ni toka po zapisu |
| Čije vreme važi | redosled dolaska na server; vreme sa uređaja se samo prikazuje | vreme uređaja: pomeranjem sata klijent bi pretekao pružaoca |
| Sukob | prva izmena koja stigne važi; ista namera (dva otkazivanja) je uspeh | poslednja važi: poništila bi prihvatanje i zauzeto mesto |
| Istek prijave | briše se isto što i pri odjavi (zahtevi, imena, vreme osvežavanja); red staje, a neposlate izmene ostaju i šalju se kada se isti korisnik ponovo prijavi; aplikacija kaže „Prijava je istekla“ i vodi na prijavu | brisanje reda: korisnik bi izgubio izmenu bez znanja |
| Odjava sa neposlatim izmenama | pita pre odjave: „Izmene koje još nisu poslate serveru: 1. Ostaće na telefonu i biće poslate kada se ponovo prijavite istim nalogom.“, sa „Ostani“ i „Odjavi se“ | slanje pre odjave: bez mreže nije moguće; tiho brisanje: zabranjeno |
| Drugi uređaj | ista mobilna aplikacija kao Windows program (pružalac) | drugi emulator: teže na jednom računaru |
| Plugin | sistemsko obaveštenje o odbijenoj operaciji (Android, Kotlin, Pigeon), bez paketa sa pub.dev-a | samo poruka u aplikaciji: korisnik ne sazna kada nije u njoj |

Pravila ponavljanja, ključa operacije, sukoba i odbijanja su u [docs/sinhronizacija.md](docs/sinhronizacija.md).

### Kako se proverava

Sve se može proveriti u svako doba dana; početni podaci imaju poslate zahteve klijenta1 kod Marka za sukob i istu nameru.

1. **Poslednji podaci bez mreže:** mobilna na emulatoru, prijava `klijent1`, Moji zahtevi. Avionski režim na emulatoru (ili `docker compose stop server`), pa osvežavanje: traka kaže „Nema veze sa serverom“, poslednje vreme osvežavanja i razlog, a lista ostaje.
2. **Pokretanje bez mreže:** ugasi aplikaciju u avionskom režimu i pokreni je ponovo: otvara se prijavljena, sa poslednjim podacima.
3. **Otkazivanje bez mreže, tačno jednom:** u avionskom režimu otkaži poslat zahtev: odmah „Čeka slanje“. Ugasi aplikaciju, vrati mrežu, pokreni je: red se šalje sam, oznaka nestaje, zahtev je otkazan jednom.
4. **Sukob, oba uređaja bez mreže:** u `apps/mobile` pokreni i `flutter run -d windows` i prijavi se kao `pruzalac1`; na emulatoru je `klijent1`. Zaustavi server (`docker compose stop server`). Na emulatoru otkaži poslat zahtev kod Marka, a na Windows-u ga prihvati: oba uređaja pokazuju „Čeka slanje“. Uključi avionski režim na emulatoru, pokreni server (`docker compose start server`) i na Windows-u dodirni „Osveži“: prihvatanje stiže prvo. Isključi avionski režim: otkazivanje izlazi iz reda, zahtev je „Prihvaćen“ na oba uređaja, a klijent vidi karticu „Server je odbio otkazivanje“, poruku i sistemsko obaveštenje (i posle ponovnog pokretanja, dok ne dodirne „Razumem“). Obrnutim redom (prvo vrati mrežu emulatoru) pružalac dobija karticu „Server je odbio prihvatanje“ sa razlogom „Zahtev je u međuvremenu otkazan.“
5. **Odjava:** sa neposlatim otkazivanjem aplikacija pita pre odjave. Posle odjave i prijave kao `klijent2` nema podataka ni reda klijenta1.
6. **Ključ i sukob mimo aplikacije:** `powershell -ExecutionPolicy Bypass -File apps\server\tool\kljuc.ps1`: isti ključ i telo daju isti odgovor sa `Idempotent-Replayed: true` i jedan efekat, drugo telo 422, sukob 409 `stale-request`, ista namera 200.
7. **Plugin:** Podešavanja → „Obaveštenja o odbijanju“: na Android-u „Uključi“ traži dozvolu, a ime kanala dolazi iz Kotlina; na Windows-u piše da obaveštenja nisu dostupna. Kada se dozvola odbije, aplikacija radi i kaže da su isključena.

Bez servera, nad lažnim podacima (`LAZNI_PODACI=true`), u Podešavanjima je prekidač „Telefon bez mreže“.

### Pokretanje iz čistog klona

Potrebni su Docker Desktop, Flutter 3.47 (Dart 3.13), Android SDK sa emulatorom za mobilnu aplikaciju i Visual Studio sa „Desktop development with C++“ za Windows verzije backoffice-a i mobilne aplikacije. Na Windows-u Flutter traži uključen **Developer Mode** (`start ms-settings:developers`) jer aplikacije koriste plugin za bezbedno skladište.

1. Baza, šema, početni podaci i server, jednom komandom iz korena:

   ```sh
   copy .env.example .env      # Linux/macOS: cp .env.example .env
   docker compose up -d
   ```

   Server je na `http://localhost:8080` (`/health` vraća `ok`). Početni podaci se upisuju pri prvom podizanju.

2. Zavisnosti za Flutter, iz korena:

   ```sh
   flutter pub get
   ```

3. Mobilna aplikacija, na Android emulatoru (server nalazi kao `10.0.2.2:8080`, bez izmene koda) i kao Windows program (drugi uređaj za proveru sukoba):

   ```sh
   cd apps/mobile
   flutter run
   flutter run -d windows
   ```

4. Backoffice na Windows-u i u pregledaču (port 8081 je u `CORS_ORIGINS`):

   ```sh
   cd apps/backoffice
   flutter run -d windows
   flutter run -d chrome --web-port 8081
   ```

Drugi server: `--dart-define=SERVER_URL=http://adresa:8080`. Bez servera, nad lažnim podacima u memoriji: `--dart-define=LAZNI_PODACI=true` (lozinka demo naloga je tada `demo`).

### Demo nalozi

Lozinka svih naloga je `DEMO_PASSWORD` iz `.env` (u `.env.example`: `soundconnect-demo`); u bazi je samo Argon2id heš.

| Nalog | Korisnik | Uloga | Aplikacija |
| --- | --- | --- | --- |
| `klijent1` | Sava Radošević | klijent | mobilna |
| `klijent2` | Mila Jovanović | klijent | mobilna |
| `pruzalac1` | Marko „Mix“ Petrović | pružalac | mobilna |
| `moderator1` | Kosta Baštić | moderator | backoffice |

Korisnik mobilne aplikacije u backoffice-u (i moderator u mobilnoj) dobija poruku zašto ne može da uđe.

### Portovi i alati

| Šta | Adresa |
| --- | --- |
| Server | `http://localhost:8080` |
| PostgreSQL | `localhost:5435` |
| Backoffice u pregledaču | `http://localhost:8081` |
| Adminer (pregled baze) | `http://localhost:8082`, posle `docker compose --profile tools up -d` |

- Poziv mimo aplikacije (pravila, prava, trka za poslednje mesto): `powershell -ExecutionPolicy Bypass -File apps\server\tool\demo.ps1`.
- Vraćanje početnih podataka: `docker compose down -v`, pa `docker compose up -d`.
- Istek prijave za proveru: `SESSION_TTL_MINUTES=1` u `.env`, pa `docker compose up -d server`.
- Server nedostupan: `docker compose stop server`; oba klijenta kažu da server nije dostupan.

### Testovi

Iz korena `flutter analyze`, a testovi iz foldera svakog dela:

| Folder | Komanda |
| --- | --- |
| `packages/domain`, `blocs`, `api_contract`, `api_mapping`, `api_client` | `dart test` (VM i pregledač) |
| `apps/server` | `dart test` (traži bazu: `docker compose up -d db`) |
| `apps/mobile`, `apps/backoffice`, `plugins/notifications` | `flutter test` |

Testovi servera rade nad posebnim bazama `soundconnect_test_*` u istom kontejneru, sa istim migracijama.

### Odluke

| Pitanje | Izbor | Odbačeno |
| --- | --- | --- |
| Pravilo koje zavisi od drugih | ograničen broj: pružalac ima najviše `capacity` aktivnih zahteva | preklapanje u vremenu (tema nema termine) |
| Ko ga konačno čuva | server, u transakciji: red pružaoca `FOR UPDATE`, pa pravilo iz domena, pa upis | ograničenje u bazi (pravilo bi postojalo dvaput); brava u memoriji (ne radi sa više servera) |
| Šta vidi zakasneli | 409 `no-free-slots` sa granicom; ista poruka kao na klijentu, pa ponovo učitan katalog | lista čekanja ili tiho ponavljanje |
| Šta koja uloga vidi | klijent svoje zahteve, pružalac upućene njemu i imena tih klijenata, moderator sve | klijent vidi tuđe zahteve kod pružaoca |
| Novac, vreme, stanja na mreži | ceo broj evra, ISO 8601 u UTC, stanja kao tekst (`in-progress`) | `double`, lokalno vreme, brojevi za stanja |
| Deo velike liste | `limit`/`offset` sa ukupnim brojem; backoffice po 50, „Učitaj još“ | sve odjednom; kursor |
| Tuđa promena | posle osvežavanja ekrana i posle odbijene akcije | WebSocket, periodično prozivanje |
| Pregledač | HttpOnly kolačić umesto tokena, CORS samo za `CORS_ORIGINS` | token u `localStorage` (dostupan skriptama) |
| Bez prijave | samo katalog (u KT4 ide na javni veb) | ceo API iza prijave |
| Ko menja tuđi zapis | moderator: otkazuje nezavršen, zatvara i vraća u izradu isporučen; pružalac: prihvata i odbija upućen njemu | klijent menja tuđi zahtev |
| Spoljni servis | obaveštenje pružaocu o novom zahtevu, iza `NotificationPort` na serveru; ključ samo u `.env` servera, za KT2 lažna implementacija | poziv servisa iz aplikacije (ključ bi bio na uređaju) |

### Demo stanja ekrana

Nad lažnim podacima (`LAZNI_PODACI=true`): u mobilnoj kartica **Podešavanja** ima prekidače „Telefon bez mreže“, „Sledeći zahtev vraća grešku“, „Sledeća lista zahteva je prazna“ i „Prijava ističe sada“; u backoffice-u je meni sa ikonicom epruvete. Nad serverom se greška veze pokazuje zaustavljanjem servera.

### Backoffice tastaturom

| Prečica | Radnja |
| --- | --- |
| ↑ ↓ | kretanje kroz zahteve |
| Enter | otvori detalj |
| Esc | zatvori detalj |
| Ctrl F | pretraga |
| Ctrl K | otkaži izabrani zahtev |
| Ctrl Enter | zatvori isporučen zahtev kao završen |
| Ctrl Shift Enter | vrati isporučen zahtev u izradu |
| F1 ili ? | pregled prečica |

Ispod 720 px širine tabela postaje lista, a izbor ostaje.