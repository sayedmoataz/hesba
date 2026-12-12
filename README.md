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
Dependencies: flutter_bloc, drift, drift_flutter, equatable (dev: drift_dev, build_runner, bloc_test).

## Run
```
flutter pub get
dart run build_runner build   # regenerates app_database.g.dart
flutter test
flutter run
```
