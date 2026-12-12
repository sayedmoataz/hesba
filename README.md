# Hesba

Local-only Flutter app that tells you the most you can spend per day until your next salary.

## Status
- Done: cycle setup (balance, next salary date, bills before salary, emergency buffer), stored locally with drift. A summary screen shows "free to spend" and days left.
- Next: today's allowance with savings pot, quick expense logging.

## Structure
```
lib/
  core/            money (int piasters), date helpers, drift database
  features/cycle/
    domain/        Cycle, Commitment, validation, CycleRepository (interface)
    data/          DriftCycleRepository
    presentation/  CycleSetupCubit, setup / summary pages
```
Localization: Arabic (default, RTL) and English via gen-l10n. Strings live in `lib/l10n/app_ar.arb` and `app_en.arb`; run `flutter gen-l10n` after editing them. Display helpers (`context.money`, `context.date`, `context.number`) in `lib/core/l10n/l10n.dart` show Arabic-Indic digits in Arabic.

Dependencies: flutter_bloc, intl, flutter_localizations, drift, drift_flutter, equatable (dev: drift_dev, build_runner, bloc_test).

## Run
```
flutter pub get
dart run build_runner build   # regenerates app_database.g.dart
flutter test
flutter run
```
