import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/app.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/core/settings/settings_store.dart';
import 'package:hesba/features/allowance/data/drift_expense_repository.dart';
import 'package:hesba/features/cycle/data/drift_cycle_repository.dart';
import 'package:hesba/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('picking Dark in settings switches the app to dark', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final store = InMemorySettingsStore();
    await tester.pumpWidget(
      HesbaApp(
        cycleRepository: DriftCycleRepository(db),
        expenseRepository: DriftExpenseRepository(db),
        settingsStore: store,
      ),
    );
    await tester.pumpAndSettle();

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold).last)).brightness;
    expect(brightness(), Brightness.light);

    await tester.tap(find.byKey(const Key('openSettings')));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
    expect(await store.read(ThemeCubit.storageKey), 'dark');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  });
}
