# Rafstoran

Sistem za rezervacije u restoranu. Gosti rezervišu sto preko mobilne aplikacije, a osoblje vodi rezervacije i raspored stolova iz backoffice aplikacije. Meni, radno vreme i slobodni termini javno su dostupni na vebu.

Primer sa vežbi iz predmeta Razvoj multiplatformskih aplikacija.

## Tim

| Ime i prezime | Broj indeksa | GitHub nalog |
| --- | --- | --- |
| Luka Petrović | — | [@github-nalog](https://github.com/github-nalog) |
| Nikola Paunović | — | [@github-nalog](https://github.com/github-nalog) |

U projektima studenata tabela sadrži oba člana tima, sa brojem indeksa.

## Zahtevi za temu

1. **Uloge.** Sistem koriste gosti i osoblje restorana, konobari i menadžer, sa različitim ovlašćenjima: gost upravlja samo svojim rezervacijama, a osoblje vidi sve.
2. **Stanja.** Rezervacija prolazi kroz više stanja: čeka potvrdu, potvrđena je, a zatim gost stiže, ne dolazi ili je rezervacija otkazana.
3. **Pravila.** Rezervacija je za najviše 12 osoba i otkazuje se najkasnije 2 sata pre termina. Isti sto ne može biti dvaput rezervisan u isto vreme; to zavisi od rezervacija drugih gostiju, pa konačno odlučuje server.
4. **Rad bez mreže.** Gost vidi svoje rezervacije i može da ih otkaže i bez signala; otkazivanje se šalje kada se veza vrati.
5. **Posao za osoblje.** Osoblje svakog dana radi sa rasporedom svih stolova i rezervacija, što je posao za veći ekran.
6. **Javni sadržaj.** Meni, radno vreme i slobodni termini zanimaju i one koji još nisu gosti, pa ima smisla da ih pronađu pretraživači.

## Delovi sistema

| Deo | Korisnici | Tehnologija | Platforme |
| --- | --- | --- | --- |
| Mobilna aplikacija | gosti | Flutter | Android |
| Backoffice | konobari, menadžeri | Flutter | Windows, veb |
| Javni veb | svi posetioci | Jaspr | pregledač |
| Server | ostali delovi sistema | Relic, PostgreSQL | Linux |
| Domenski paket | svi delovi sistema | Dart | sve |

Svi delovi koriste isti domenski paket, u kome su model i pravila. Server čuva podatke i ponovo proverava svako pravilo.

```mermaid
flowchart LR
  M[Mobilna aplikacija] --> S[Server]
  B[Backoffice] --> S
  W[Javni veb] --> S
  S --> DB[(PostgreSQL)]
```

## Stanje projekta

Opis sistema. Detaljan opis domena i kod dodaju se tokom semestra.

## Pokretanje

Potrebni su Docker (Docker Desktop na Windows-u i macOS-u) i Flutter 3.47.6.

### Baza i server

Iz korena repozitorijuma:

```sh
cp .env.example .env    # Windows: copy .env.example .env
docker compose up -d
```

`compose.yaml` podiže tri servisa:

| Servis | Šta radi | Adresa |
| --- | --- | --- |
| `db` | PostgreSQL 17 | `localhost:5435` |
| `migrate` | dbmate primeni migracije iz `apps/server/migrations`, pa izlazi | — |
| `server` | server u Dartu na Relic-u, slika iz `apps/server/Dockerfile` | http://localhost:8080 |

Lozinka baze, `DEMO_PASSWORD`, `JWT_SECRET` i portovi su u `.env`, koji nije u git-u. Ako je port zauzet, promenite ga u `.env`: `POSTGRES_PORT` (i isti port u `DATABASE_URL`), `SERVER_PORT` (aplikacije tada pokrenite sa `--dart-define=SERVER_URL=http://localhost:<port>`) ili `ADMINER_PORT`. Kada je baza prazna, server upisuje početne podatke.

Provera: `docker compose ps -a` (servis `migrate` je `Exited (0)`) i `curl localhost:8080/health` (odgovor `ok`; u PowerShell-u `curl.exe`).

| Komanda | Šta radi |
| --- | --- |
| `docker compose logs server` | ispis servera; `logs migrate` za migracije |
| `docker compose up -d --build server` | nova slika servera posle izmene u `apps/server` ili u paketima |
| `docker compose down` | gasi sistem, podaci ostaju |
| `docker compose down -v` | gasi sistem i briše bazu; sledeći `up -d` kreće od nule |

Baza u pregledaču: `docker compose --profile tools up -d adminer`, pa http://127.0.0.1:8082 (prijava ide sama, podacima iz `.env`). SQL iz terminala: `docker compose exec db psql -U rafstoran -d rafstoran`.

Server bez kontejnera, za debugger i brži restart:

```sh
docker compose stop server
cd apps/server
dart run bin/server.dart    # Ctrl+C zaustavlja
```

Testovi servera traže pokrenutu bazu i rade nad posebnom bazom `rafstoran_test`: u `apps/server` pokrenuti `dart test`.

### Aplikacije

Aplikacije rade nad serverom. Android emulator ga nalazi na `10.0.2.2:8080`, a telefon na mreži uz `flutter run --dart-define=SERVER_URL=http://<IP računara>:8080`. Pregledač sme da zove server samo sa adrese iz `CORS_ORIGINS` u `.env`; `.env.example` dozvoljava backoffice (`http://localhost:8081`), konzolu (`http://localhost:8083`) i javni veb (`http://localhost:8084`).

Svaka aplikacija u svom terminalu, iz korena repozitorijuma:

```sh
cd apps/mobile
flutter run
```

```sh
cd apps/backoffice
flutter run -d macos    # ili -d windows, ili -d chrome --web-port 8081
```

```sh
cd apps/console
flutter run -d macos    # ili -d windows, ili -d chrome --web-port 8083
```

Konzola prikazuje zahtev, odgovor servera i poruku koju bi prikazala aplikacija. Pozivi koji traže nalog idu posle koraka Prijava. Na desktopu konzola ima i dugmad za Adminer, bazu od nule i novu sliku servera.

### Javni veb

Stranice nastaju pri build-u, sa podacima sa servera (`SERVER_URL`, podrazumevano `http://localhost:8080`); bez servera build ide sa `--dart-define=FAKE_DATA=true`.

```sh
dart pub global activate jaspr_cli 0.23.5    # jednom
cd apps/public_web
jaspr build
dart run tool/serve.dart
```

Stranice su na http://localhost:8084. Ostrvo na `/termini` zove server iz pregledača. Za razvoj: `jaspr serve`.

Adresa koja ne postoji, i adresa jela koje ne postoji, daje stranicu „nije pronađeno“ sa statusom 404. Isto rade Firebase Hosting i GitHub Pages; `python3 -m http.server` umesto nje šalje svoju stranicu.

### Demo nalozi

Lozinka za sve naloge je vrednost `DEMO_PASSWORD` iz `.env`. Konzola se prijavljuje bilo kojim od njih.

| Nalog | Uloga | Aplikacija |
| --- | --- | --- |
| `guest1`, `guest2` | gost | mobilna |
| `waiter1` | konobar | backoffice |
| `manager1` | menadžer | backoffice |

### Provera brisanja naloga

Nalog `guest2` služi za proveru brisanja. Prijava preko `curl`-a daje token (Linux, macOS ili Git Bash na Windows-u):

```sh
password=$(sed -n 's/^DEMO_PASSWORD=//p' .env)
token=$(curl -s localhost:8080/api/v1/sessions -H 'Content-Type: application/json' \
  -d "{\"username\":\"guest2\",\"password\":\"$password\"}" | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
curl -s localhost:8080/api/v1/sessions/current -H "Authorization: Bearer $token"
```

Odgovor je nalog Ane Petrović. Zatim u mobilnoj aplikaciji: prijava kao `guest2`, pa Nalog → Obriši nalog, uz lozinku. Posle brisanja isti zahtev sa tokenom vraća 401 (`session-expired`), a nova prijava 401 (`invalid-credentials`). Nalog se vraća bazom od nule: `docker compose down -v && docker compose up -d`.

### Merenje pokretanja

Meri se hladno pokretanje mobilne aplikacije do prvog Flutter frejma, na profile build-u. `adb` mora biti na PATH-u.

```sh
cd apps/mobile
flutter build apk --profile --dart-define=FAKE_DATA=true
dart run tool/measure_startup.dart --runs 15 --device emulator-5554
```

Skripta odbacuje 3 zagrevanja i za prvi frejm ispisuje srednju vrednost, medijanu i interval poverenja od 95 %. Svako pokretanje dodaje u `build/startup_runs.csv`, sa commit-om i uređajem. Za poređenje dve varijante: `dart run tool/measure_startup.dart pre.apk posle.apk` (pokretanja idu naizmenično).

## Testovi

### Tri pravila i testovi koji ih čuvaju

Za svako pravilo postoji test koji pada kada se pravilo pokvari.

| Pravilo | Gde je u kodu | Test |
| --- | --- | --- |
| Gost otkazuje najkasnije 2 h pre početka termina | `cancelReservation` u `packages/domain/lib/src/reservation/transitions.dart` | `packages/domain/test/transitions_test.dart`, „R4 · cancelReservation refuses the guest one minute after the deadline“ |
| Gost otkazuje samo svoju rezervaciju | `AccessPolicy.canCancel` u `packages/domain/lib/src/reservation/access_policy.dart` | `packages/domain/test/access_policy_test.dart`, „a waiter cancels until two hours before the start, the manager until the start, a guest only their own“ |
| Jedan sto u terminu, jedna rezervacija | ograničenje `reservations_no_double_booking` u `apps/server/migrations/20261029100000_restaurant.sql` | `apps/server/test/server_test.dart`, „two guests at the same moment for the last table: the database lets exactly one in“ |

Testovi domena: u `packages/domain` pokrenuti `dart test`. Test servera traži bazu, kao u odeljku Baza i server.

### Integracioni test

Glavni tok gosta (rezervacija stola za sutra, pa otkazivanje) prolazi kroz ekrane mobilne aplikacije na emulatoru, simulatoru ili telefonu, nad ugrađenim podacima, bez servera:

```sh
cd apps/mobile
flutter test integration_test/guest_flow_test.dart -d emulator-5554    # ime uređaja daje flutter devices
```

## Isporuka

CI (`.github/workflows/ci.yml`) pri svakom push-u pokreće testove i pravi build za objavu svake platforme. Buildovi su artefakti run-a, a push taga `v*` pravi GitHub Release sa svim buildovima. Verzija dolazi iz taga (`v1.2.0` daje 1.2.0), a broj build-a (Android `versionCode`) je redni broj run-a.

AAB potpisuje CI upload ključem iz GitHub Secrets (`UPLOAD_KEYSTORE_BASE64`, `UPLOAD_KEYSTORE_PASSWORD`, `UPLOAD_KEY_ALIAS`, `UPLOAD_KEY_PASSWORD`). Otisak SHA-256 sertifikata:

```text
32:B2:86:5F:4A:50:2B:58:9F:28:F0:12:59:BE:3A:7D:F4:AF:65:18:CD:7F:1E:69:46:AD:C5:26:CC:EA:A6:93
```

Provera preuzetog AAB-a: `keytool -printcert -jarfile rafstoran-mobile.aab`, red `SHA256`.
