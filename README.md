# Taller

Offline-first, forint alapú, borítékos költségvetés-kezelő (envelope
budgeting) alkalmazás Flutterben, iOS-re és Androidra egyetlen kódbázisból.

**Fázis 1 – offline, egyeszközös MVP.** Ebben a fázisban nincs backend,
nincs felhőszinkronizáció, nincs banki API-integráció és nincs
regisztráció/bejelentkezés sem. Minden adat kizárólag az eszközön, helyi
SQLite adatbázisban tárolódik.

## Fő funkciók

- **Onboarding** – első indításkor rövid bevezető a borítékos költségvetés
  logikájába, majd egy varázsló, amely létrehozza az első fiókot
  (nyitóegyenleggel) és a kezdő kategóriákat.
- **Kezdőlap (dashboard)** – a beosztható pénz (ready to assign) összege,
  a leginkább túlköltött kategóriák, hónapváltás és gyors
  tranzakció-rögzítés egy helyen.
- **Fiókok** – folyószámla, készpénz, hitelkártya és megtakarítás típusú
  fiókok kezelése; az egyenleg mindig a tranzakciókból számolódik.
- **Büdzsé** – havi bontásban pénz hozzárendelése kategóriákhoz, soronként
  a hozzárendelt / aktivitás / elérhető összegekkel. A be nem osztott pénz
  a YNAB-logika szerint átgördül a következő hónapra.
- **Tranzakciók** – kiadások és bevételek rögzítése, szerkesztése és
  törlése; szűrés fiókra, kategóriára és szabad szövegre.
- **Riportok** – kategóriánkénti költés kördiagramon, valamint az utolsó
  hat hónap költési trendje vonaldiagramon (`fl_chart`).
- **Alkalmazászár** – opcionális PIN-kód és biometrikus azonosítás
  (Face ID / ujjlenyomat). A PIN sózott SHA-256 hash-ként, secure
  storage-ban tárolódik, soha nem kerül lemezre olvasható formában.
- **Magyar felület** – teljes magyar lokalizáció `.arb` fájlokból, magyar
  konvenciók szerinti forint- és dátumformázással.

## Architektúra

Réteges felépítés (clean architecture): a domain réteg tiszta Dart,
Flutter- és Drift-függőség nélkül; a presentation réteg kizárólag
BLoC-okon keresztül kommunikál az üzleti logikával; a perzisztencia a
repository interfészek mögé van rejtve.

```
lib/
  core/              -> közös infrastruktúra: téma, router, formázók,
                        lokalizációs helper, biztonsági szolgáltatások
  domain/
    entities/        -> tiszta üzleti objektumok (Account, Category,
                        Transaction, BudgetMonth, YearMonth, ...)
    usecases/        -> üzleti műveletek (RecordTransaction,
                        CalculateReadyToAssign, ...)
    repositories/    -> repository interfészek (abstract class)
  data/
    local/           -> Drift táblák és DAO-k (SQLite)
    repositories/    -> a repository interfészek Drift-alapú implementációi
  presentation/
    <feature>/       -> képernyőnként: bloc/, screens/, widgets/
  l10n/              -> .arb fordítási fájlok + generált AppLocalizations
test/                -> a lib/ struktúráját tükröző unit- és widget-tesztek
integration_test/    -> end-to-end happy path teszt
```

## Tech stack

- `flutter_bloc` – state management (esemény → állapot mintázat)
- `drift` – helyi SQLite perzisztencia, generált típusbiztos lekérdezésekkel
- `go_router` – navigáció (shell route + alsó navigációs sáv)
- `fl_chart` – diagramok a riportokhoz
- `intl` + `flutter_localizations` – magyar lokalizáció, forintformázás
- `local_auth` + `flutter_secure_storage` + `crypto` – alkalmazászár
  (biometria, PIN-hash, biztonságos tárolás)
- `uuid` – entitás-azonosítók generálása
- `bloc_test`, `flutter_test`, `integration_test` – tesztelés

## Beüzemelés

### Előfeltételek

- Flutter SDK (stable csatorna) – `flutter --version`
- Xcode + CocoaPods az iOS buildhez és szimulátorhoz
- Android SDK és legalább egy AVD az Android buildhez és emulátorhoz

A toolchain ellenőrzése:

```bash
flutter doctor
```

### Függőségek telepítése

```bash
flutter pub get
```

### Kódgenerálás (Drift)

A Drift adatbázis-osztályokat a `build_runner` generálja. A táblák
módosítása után futtasd:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Fejlesztés közben, folyamatos újrageneráláshoz:

```bash
dart run build_runner watch --delete-conflicting-outputs
```

### Futtatás

```bash
flutter devices    # elérhető szimulátorok/emulátorok listázása
flutter run        # futtatás a kiválasztott eszközön
```

## Lokalizáció

A felület összes szövege `.arb` fájlokban él: a `lib/l10n/app_hu.arb` az
aktív magyar fordítás, az `app_en.arb` pedig a jövőbeli angol kiadás
előkészítése (az MVP-ben csak a magyar nyelv van bekapcsolva). A generált
`AppLocalizations` osztályt a `flutter gen-l10n` parancs frissíti, de a
`flutter run` és a `flutter test` is automatikusan legenerálja.

Új szöveg felvételekor mindkét `.arb` fájlba vedd fel a kulcsot, majd a
képernyőn a `context.l10n.<kulcs>` formában hivatkozz rá.

## Tesztelés

Statikus ellenőrzés és a teljes unit-/widget-tesztkészlet:

```bash
flutter analyze
flutter test
```

End-to-end happy path teszt (fiók létrehozása → kategória → pénz
hozzárendelése → tranzakció rögzítése → az egyenlegek és a büdzsé
ellenőrzése), valós eszközön vagy szimulátoron:

```bash
flutter test integration_test/app_test.dart -d <device-id>
```

## Biztonsági megjegyzések

- A PIN-kód kizárólag sózott SHA-256 hash-ként tárolódik a platform secure
  storage-ában (iOS Keychain / Android Keystore), plaintextben sehol nem
  jelenik meg és nem kerül logba.
- A zár a háttérből való visszatéréskor automatikusan újra bekapcsol.
- Ha a secure storage nem elérhető, az alkalmazás szándékosan nyitva marad
  (fail-open): a zár az alkalmi kíváncsiskodás ellen véd, nem egy
  kompromittált eszköz ellen.

## Fejlesztői segédeszközök

Kézi teszteléshez a `lib/data/local/dev_seed.dart` fájl `seedDevDatabase`
függvénye mintaadatokkal tölti fel a helyi adatbázist. Csak debug módban
futtatható (`kDebugMode` assert védi), és a production kód sehol nem
hivatkozik rá.
