# Rad bez mreže: pravila ponavljanja, sukoba i odbijanja

Ovo su pravila po kojima mobilna aplikacija radi bez mreže i po kojima server odlučuje kada se izmene sa dva uređaja
sudare. Svako pravilo postoji u kodu na jednom mestu; ovde je napisano šta važi i gde je.

| Pravilo | Kôd |
| --- | --- |
| Ponavljanje | `retriesAfter` i `retryEvery` u `packages/domain/lib/src/offline.dart` |
| Red operacija i slanje | `LocalFirstRequests` u `apps/mobile/lib/data/local_first_requests.dart` |
| Sukob i ista namera | `resolveAction` u `packages/domain/lib/src/sync.dart` |
| Ključ operacije na serveru | `IdempotencyKeys` u `apps/server/lib/src/idempotency.dart` |
| Testovi sukoba i ključa na pravoj bazi | `apps/server/test/sync_test.dart` |

## Šta radi bez mreže

- **Ekrani:** Moji zahtevi (lista) i detalj zahteva čitaju samo lokalnu bazu (SQLite, drift). Odgovor servera se
  upisuje u bazu, a ekran promenu dobija kroz tok (`Stream`). Traka ispod naslova uvek kaže stanje veze i vreme
  poslednjeg uspešnog osvežavanja; kada osvežavanje ne uspe, prethodni podaci ostaju, uz razlog.
- **Operacije bez mreže:** klijent otkazuje poslat zahtev; pružalac prihvata ili odbija poslat zahtev. Nijedna ne
  zauzima novo mesto (poslat zahtev već drži mesto). Katalog, slanje novog zahteva, potvrda isporuke i revizija traže
  mrežu, jer o slobodnim mestima i broju revizija odlučuje server.
- **Pokretanje bez mreže:** aplikacija se otvara sa poslednjim prijavljenim korisnikom i njegovim poslednjim podacima.
- **Odjava:** briše podatke te prijave (zahteve, pružaoce, imena klijenata, vreme osvežavanja), i bez mreže. Ostaju
  samo neposlate operacije, vezane za tog korisnika; šalju se tek kada se on ponovo prijavi. Ako ih ima, aplikacija
  pita pre odjave. Drugi korisnik na istom telefonu vidi samo ono što njegova uloga sme i ne vidi tuđi red.

## Pravilo ponavljanja

1. Operacija ulazi u **trajni red** u lokalnoj bazi i na ekranu se odmah vidi kao „Čeka slanje“.
2. Pri upisu dobija **ključ** (128 nasumičnih bitova, heksadecimalno). Ključ se ne menja i ide uz **svaki** pokušaj, u
   zaglavlju `Idempotency-Key`.
3. Red se šalje **sam, bez akcije korisnika**: odmah posle upisa, pri pokretanju aplikacije (prvo osvežavanje), kada
   se aplikacija vrati u prvi plan i **na svakih 10 s** dok ima neposlatih operacija ili dok server nije dostupan
   (tako red primeti i da se veza vratila).
4. Operacije idu redom kojim su napravljene, najstarija prva. Kada server nije dostupan za jednu, ostale čekaju
   sledeći pokušaj.
5. Šta se dešava posle pokušaja:

   | Odgovor | Šta red radi |
   | --- | --- |
   | uspeh (i ponovljen sačuvan odgovor) | operacija izlazi iz reda, zahtev se upisuje u bazu |
   | nema veze, isteklo vreme, greška servera (5xx), `idempotency-key-in-use` | ostaje u redu, sledeći pokušaj za **10 s**; ponavlja se dok ne uspe ili ne bude odbijena |
   | istekla prijava | red staje; operacija ostaje i čeka da se **isti** korisnik ponovo prijavi |
   | server je odbio po pravilu (4xx sa kodom iz domena) | izlazi iz reda kao **odbijena** (vidi dole) |

6. Neposlata operacija se nikad ne briše tiho i nikad ne šalje u ime drugog korisnika.

## Ključ operacije na serveru

- Prvi zahtev sa ključem zauzme ključ, izvrši se i server sačuva odgovor.
- **Isti ključ i isto telo:** server vraća sačuvan odgovor sa zaglavljem `Idempotent-Replayed: true`, bez novog efekta
  (jedan zapis u bazi).
- **Isti ključ, drugo telo ili putanja:** 422 `idempotency-key-reused`.
- **Isti ključ dok se prvi još izvršava:** 409 `idempotency-key-in-use`; klijent to ponavlja kao privremenu grešku.
- Odgovor 5xx se ne pamti, pa ponovljeni pokušaj zaista ponovo pokušava.
- Ključ važi za jednog korisnika i pamti se **24 h**. Ključ zauzet, a bez odgovora (server pao usred obrade), posle
  60 s sme ponovo da se zauzme.

## Pravilo sukoba

- **Odlučuje redosled dolaska na server: prva izmena koja stigne važi.** Vreme sa uređaja se čuva i prikazuje
  („napravljeno na telefonu u 14:02“), ali ne odlučuje, jer bi pomeranjem sata klijent mogao da „pretekne“ pružaoca.
- Svaka akcija nosi stanje koje je korisnik video (`from`). Ako se zahtev u međuvremenu promenio, server odbija sa
  409 `stale-request` i javlja trenutno stanje, umesto izmene za koju korisnik nije znao.
- **Sukob:** klijent otkaže poslat zahtev, a pružalac ga prihvati (ili odbije), obojica bez mreže. Čija izmena prva
  stigne na server, ta važi; druga se odbija sa razlogom („Pružalac je u međuvremenu prihvatio zahtev.“ ili „Zahtev je
  u međuvremenu otkazan.“). Poslednja izmena ne pobeđuje, jer bi poništila odluku drugog korisnika bez njegovog znanja.
- **Ista namera:** klijent i moderator otkažu isti zahtev. Kada otkazivanje klijenta stigne, zahtev je već otkazan,
  a klijent je imao pravo da ga otkaže: to je uspeh bez novog upisa. Oba uređaja završe sa stanjem „Otkazan“.
- Posle svake operacije iz reda (uspele ili odbijene) aplikacija upisuje stanje sa servera, pa svi uređaji završe sa
  istim stanjem.

## Odbijena operacija

1. Izlazi iz reda i upisuje se u lokalnu bazu kao odbijena (šta, zašto, kada je napravljena, kada je odbijena).
2. Lokalno stanje se vraća na stanje sa servera (na primer „Prihvaćen“ umesto „Otkazan“).
3. Korisnik saznaje i kada nije na tom ekranu, i posle ponovnog pokretanja:
   - kartica „Server je odbio otkazivanje“ (ili „prihvatanje“, „odbijanje“) sa razlogom na listi i u detalju zahteva, dok je korisnik ne potvrdi
     dugmetom „Razumem“ (ostaje i posle gašenja aplikacije);
   - poruka na dnu ekrana, na bilo kom ekranu;
   - sistemsko obaveštenje telefona (sopstveni plugin `plugins/notifications`); dodir otvara aplikaciju. Na Windows-u ili
     bez dozvole obaveštenja nema, a kartica i poruka ostaju.
4. Poruke razlikuju „nema veze sa serverom“ od „server je odbio“ i ne sadrže tehnički tekst.
