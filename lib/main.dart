import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/db/app_database.dart';
import 'core/settings/settings_store.dart';
import 'features/allowance/data/drift_expense_repository.dart';
import 'features/cycle/data/drift_cycle_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  runApp(
    HesbaApp(
      cycleRepository: DriftCycleRepository(db),
      expenseRepository: DriftExpenseRepository(db),
      settingsStore: DriftSettingsStore(db),
    ),
  );
}
