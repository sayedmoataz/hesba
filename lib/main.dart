import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/db/app_database.dart';
import 'core/settings/settings_store.dart';
import 'features/allowance/data/drift_expense_repository.dart';
import 'features/cycle/data/drift_cycle_repository.dart';
import 'features/settings/presentation/cubit/locale_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  final settings = DriftSettingsStore(db);
  final locale = await LocaleCubit.readSaved(settings);
  runApp(
    HesbaApp(
      cycleRepository: DriftCycleRepository(db),
      expenseRepository: DriftExpenseRepository(db),
      settingsStore: settings,
      locale: locale,
    ),
  );
}
