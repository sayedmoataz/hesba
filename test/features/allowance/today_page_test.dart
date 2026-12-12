import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/app.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/features/allowance/data/drift_expense_repository.dart';
import 'package:hesba/features/cycle/data/drift_cycle_repository.dart';
import 'package:hesba/features/cycle/domain/cycle.dart';
import 'package:material_ui/material_ui.dart';

late AppDatabase _db;

/// Unmounts the app (cancelling drift streams) before closing the database
/// once drift's stream-cleanup timers have fired; otherwise close() hangs.
Future<void> closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await _db.close();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  /// 3,000 EGP free from today over 10 days: 300 a day.
  Future<DriftExpenseRepository> pumpApp(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    _db = db;
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final cycles = DriftCycleRepository(db);
    await tester.runAsync(
      () => cycles.saveCycle(
        Cycle(
          startingBalancePiasters: 300000,
          startDate: today,
          nextSalaryDate: today.add(const Duration(days: 10)),
          emergencyBufferPiasters: 0,
        ),
      ),
    );
    final expenses = DriftExpenseRepository(db);
    await tester.pumpWidget(
      HesbaApp(
        cycleRepository: cycles,
        expenseRepository: expenses,
        locale: locale,
      ),
    );
    await settle(tester);
    return expenses;
  }

  testWidgets('shows today\'s allowance after setup', (tester) async {
    await pumpApp(tester);
    expect(find.text('300 EGP'), findsWidgets);
    expect(find.textContaining('10 days until salary'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('logging an expense lowers what is left today', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('addExpense')));
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('expenseAmount')),
        matching: find.byType(TextField),
      ),
      '45.5',
    );
    await tester.enterText(find.byKey(const Key('expenseNote')), 'Koshary');
    await tester.tap(find.byKey(const Key('saveExpense')));
    await settle(tester);

    expect(
      tester.widget<Text>(find.byKey(const Key('remainingToday'))).data,
      '254.50 EGP',
    );
    expect(find.text('Koshary'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('overspending with an empty pot says what it costs later', (
    tester,
  ) async {
    final repo = await pumpApp(tester);
    await tester.runAsync(
      () => repo.add(amount: 35000, spentAt: DateTime.now()),
    );
    await settle(tester);
    expect(find.text('Over by 50 EGP'), findsOneWidget);
    expect(find.byKey(const Key('uncoveredNote')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('Arabic UI is right-to-left with Arabic digits', (tester) async {
    await pumpApp(tester, locale: const Locale('ar'));
    expect(
      Directionality.of(
        tester.element(find.byKey(const Key('remainingToday'))),
      ),
      TextDirection.rtl,
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('remainingToday'))).data,
      '٣٠٠ ج.م',
    );
    expect(find.text('المتاح للصرف النهارده'), findsOneWidget);
    expect(find.textContaining('١٠ أيام على المرتب'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('rejects an empty amount', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('addExpense')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('saveExpense')));
    await tester.pump();
    expect(find.text('Enter an amount like 45 or 12.50'), findsOneWidget);
    await closeApp(tester);
  });
}

/// Drift runs queries on real async work, so let it run between frames.
/// No pumpAndSettle: the loading spinner animates forever.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }
}
