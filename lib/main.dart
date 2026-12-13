import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/backup/backup_files.dart';
import 'core/db/app_database.dart';
import 'core/db/drift_backup_service.dart';
import 'core/home_widget/home_widget_bridge.dart';
import 'core/launch/launch_actions.dart';
import 'core/reminder/reminder_scheduler.dart';
import 'core/settings/settings_store.dart';
import 'features/budget/data/drift_budget_repository.dart';
import 'features/settings/presentation/cubit/locale_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  final settings = DriftSettingsStore(db);
  final locale = await LocaleCubit.readSaved(settings);
  // The reminder and the home screen widget exist on Android only.
  final android = defaultTargetPlatform == TargetPlatform.android;
  runApp(
    HesbaApp(
      budgetRepository: DriftBudgetRepository(db),
      backupService: DriftBackupService(db),
      backupFiles: android ? PlatformBackupFiles() : null,
      launchActions: PlatformLaunchActions(),
      reminderScheduler: android ? PlatformReminderScheduler() : null,
      homeWidget: android ? PlatformHomeWidgetBridge() : null,
      settingsStore: settings,
      locale: locale,
    ),
  );
}
