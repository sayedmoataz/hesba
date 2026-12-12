import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/app.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/core/settings/settings_store.dart';
import 'package:hesba/features/allowance/data/drift_expense_repository.dart';
import 'package:hesba/features/cycle/data/drift_cycle_repository.dart';
import 'package:hesba/features/settings/presentation/cubit/locale_cubit.dart';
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
        locale: const Locale('en'),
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

  testWidgets('switching language to English saves it and flips to LTR', (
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
    expect(find.text('جهّز دورة المرتب'), findsOneWidget);

    await tester.tap(find.byKey(const Key('openSettings')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Language'))),
      TextDirection.ltr,
    );
    expect(await store.read(LocaleCubit.storageKey), 'en');
    expect(await LocaleCubit.readSaved(store), const Locale('en'));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  });

  test('a missing or unknown saved language falls back to Arabic', () async {
    final store = InMemorySettingsStore();
    expect(await LocaleCubit.readSaved(store), const Locale('ar'));
    await store.write(LocaleCubit.storageKey, 'fr');
    expect(await LocaleCubit.readSaved(store), const Locale('ar'));
  });
}
