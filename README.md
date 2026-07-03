# Taller

Offline-first, HUF alapú envelope-budgeting alkalmazás Flutterben, iOS és
Android platformra egy kódbázisból.

**Fázis 1 – offline, egyeszközös MVP.** Nincs backend, felhő szinkron, bank
API integráció vagy regisztráció/bejelentkezés ebben a fázisban.

## Architektúra

Réteges (clean architecture) felépítés:

```
lib/
  core/              -> közös util, téma, konstansok, formázók, router
  domain/
    entities/
    usecases/
    repositories/    -> interfészek (abstract class)
  data/
    local/           -> drift táblák, DAO-k
    repositories/    -> interfész implementációk
  presentation/
    <feature>/
      bloc/
      screens/
      widgets/
test/
  (a fenti struktúrát tükrözve)
```

## Tech stack

- `flutter_bloc` – state management
- `drift` – local SQLite perzisztencia
- `fl_chart` – grafikonok
- `go_router` – navigáció
- `intl` + `flutter_localizations` – HU lokalizáció, HUF formázás
- `local_auth` + `flutter_secure_storage` – PIN/biometrikus zár
- `bloc_test`, `flutter_test` – tesztelés

## Setup

### Előfeltételek

- Flutter SDK (stable csatorna) – `flutter --version`
- Xcode + CocoaPods (iOS build/szimulátor)
- Android SDK + legalább egy AVD (Android build/emulátor)

Ellenőrizd a toolchaint:

```bash
flutter doctor
```

### Függőségek telepítése

```bash
flutter pub get
```

### Kódgenerálás (Drift)

A Drift adatbázis-osztályok `build_runner`-rel generálódnak. Minden
táblamódosítás után futtasd:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Fejlesztés közben, folyamatos generáláshoz:

```bash
dart run build_runner watch --delete-conflicting-outputs
```

### Futtatás

```bash
flutter devices        # elérhető szimulátorok/emulátorok listázása
flutter run             # futtatás a kiválasztott eszközön
```

### Ellenőrzés

```bash
flutter analyze
flutter test
```
