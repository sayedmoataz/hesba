import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/app.dart';
import 'package:hesba/core/backup/backup_files.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/core/db/drift_backup_service.dart';
import 'package:hesba/core/settings/settings_store.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('a backup is saved to a file and restored from one', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final now = DateTime(2026, 12, 7, 10);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = DriftBudgetRepository(db, clock: () => now);
    await repo.createCycle(
      startDate: DateTime(2026, 12, 1),
      salaryDate: DateTime(2026, 12, 21),
      openingBalance: 800000,
      emergencyBuffer: 0,
    );
    final files = _FakeFiles();
    // The language is in the backup too.
    await DriftSettingsStore(db).write('locale', 'en');
    await tester.pumpWidget(
      HesbaApp(
        budgetRepository: repo,
        backupService: DriftBackupService(db),
        backupFiles: files,
        settingsStore: DriftSettingsStore(db),
        clock: () => now,
        refreshAtMidnight: false,
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openSettings')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('backupSaveFile')));
    await tester.pumpAndSettle();
    expect(
      files.savedName,
      matches(RegExp(r'^hesba-backup-\d{4}-\d\d-\d\d\.json$')),
    );
    expect(files.saved, contains('hesba-backup'));
    expect(find.text('Backup saved.'), findsOneWidget);

    // Spent after the backup: restoring brings it back to before.
    await repo.addExpense(amount: 10000, at: now);
    await tester.pumpAndSettle();

    // Cancelled picker: nothing happens.
    files.toOpen = null;
    await tester.tap(find.byKey(const Key('backupOpenFile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('backupRestoreConfirm')), findsNothing);

    files.toOpen = files.saved;
    await tester.tap(find.byKey(const Key('backupOpenFile')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('backupRestoreBody'))).data,
      allOf(startsWith('This backup is from '), contains('replaces all')),
    );
    // Cancel keeps everything.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect((await repo.loadActive())!.expenses, hasLength(1));

    await tester.tap(find.byKey(const Key('backupOpenFile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backupRestoreConfirm')));
    await tester.pumpAndSettle();
    expect(find.text('Backup restored.'), findsOneWidget);
    expect((await repo.loadActive())!.expenses, isEmpty);

    // A file that isn't a backup is refused before asking.
    files.toOpen = 'hello';
    await tester.tap(find.byKey(const Key('backupOpenFile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('backupRestoreConfirm')), findsNothing);
    expect(find.text("That text isn't a Hesba backup."), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  });
}

class _FakeFiles implements BackupFiles {
  String? savedName;
  String? saved;
  String? toOpen;

  @override
  Future<bool> save(String fileName, String text) async {
    savedName = fileName;
    saved = text;
    return true;
  }

  @override
  Future<String?> open() async => toOpen;
}
