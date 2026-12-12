import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Key, Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/app.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/features/allowance/data/drift_expense_repository.dart';
import 'package:hesba/features/cycle/data/drift_cycle_repository.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('first launch shows the setup form and validates', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      HesbaApp(
        cycleRepository: DriftCycleRepository(db),
        expenseRepository: DriftExpenseRepository(db),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Set up your cycle'), findsOneWidget);

    await tester.tap(find.byKey(const Key('saveCycle')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid amount'), findsOneWidget);
    expect(find.text('Pick the day your next salary arrives'), findsOneWidget);
  });
}
