import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/features/allowance/data/drift_expense_repository.dart';
import 'package:hesba/features/allowance/domain/allowance.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:hesba/features/budget/data/legacy_budget_importer.dart';
import 'package:hesba/features/cycle/data/drift_cycle_repository.dart';
import 'package:hesba/features/cycle/domain/commitment.dart';
import 'package:hesba/features/cycle/domain/cycle.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  /// Writes data the way the first version's screens do.
  Future<Cycle> seedOldData() async {
    final cycle = await DriftCycleRepository(db).saveCycle(
      Cycle(
        startingBalancePiasters: 500000,
        startDate: DateTime.utc(2026, 12, 8),
        balanceRecordedOn: DateTime.utc(2026, 12, 10),
        nextSalaryDate: DateTime.utc(2026, 12, 20),
        emergencyBufferPiasters: 50000,
        commitments: const [
          Commitment(title: 'Rent', amountPiasters: 100000),
          Commitment(title: 'Internet', amountPiasters: 30000, isPaid: true),
        ],
      ),
    );
    final expenses = DriftExpenseRepository(db);
    // Before the balance was recorded: already reflected in it.
    await expenses.add(amount: 20000, spentAt: DateTime(2026, 12, 9, 20));
    await expenses.add(
      amount: 10000,
      spentAt: DateTime(2026, 12, 10, 0, 30),
      note: 'Breakfast',
    );
    await expenses.add(amount: 15000, spentAt: DateTime(2026, 12, 12, 18));
    return cycle;
  }

  test('money left after import matches the old data', () async {
    final oldCycle = await seedOldData();
    final oldExpenses = await DriftExpenseRepository(db)
        .watchSince(oldCycle.balanceRecordedOn)
        .first;
    final today = DateTime(2026, 12, 13, 9);
    final oldAllowance = calculateAllowance(
      cycle: oldCycle,
      expenses: oldExpenses,
      today: today,
    );

    final id = await LegacyBudgetImporter(db).importOnce();
    expect(id, isNotNull);

    final imported = (await DriftBudgetRepository(db).loadActive())!;
    expect(imported.cycle.startDate, DateTime.utc(2026, 12, 10));
    expect(imported.cycle.salaryDate, DateTime.utc(2026, 12, 20));
    expect(imported.cycle.openingBalance, 500000);
    expect(imported.cycle.emergencyBuffer, 50000);
    expect(imported.commitments.map((c) => c.title), ['Rent']);
    expect(imported.expenses.map((e) => e.amount), [10000, 15000]);
    expect(imported.expenses.first.note, 'Breakfast');

    // Old: balance - expenses since recording - unpaid - buffer.
    final oldMoneyLeft =
        oldCycle.spendablePiasters -
        oldExpenses.fold<int>(0, (s, e) => s + e.amount);
    expect(oldMoneyLeft, 325000);

    final r = imported.replay(today);
    expect(r.today!.remaining, oldMoneyLeft);
    // Same 10-day plan as the old version: 350000 / 10.
    expect(r.closedDays.first.daily, 35000);
    expect(r.today!.daysLeft, oldAllowance.daysLeft);
  });

  test('runs only once', () async {
    await seedOldData();
    final importer = LegacyBudgetImporter(db);
    expect(await importer.importOnce(), isNotNull);
    expect(await importer.importOnce(), isNull);
    expect(await db.select(db.budgetCycles).get(), hasLength(1));
    expect(await db.select(db.budgetEvents).get(), hasLength(2));
  });

  test('does nothing without old data', () async {
    expect(await LegacyBudgetImporter(db).importOnce(), isNull);
    expect(await db.select(db.budgetCycles).get(), isEmpty);
  });

  test('does nothing when a budget cycle already exists', () async {
    await seedOldData();
    await DriftBudgetRepository(db).createCycle(
      startDate: DateTime(2026, 12, 12),
      salaryDate: DateTime(2026, 12, 20),
      openingBalance: 1,
      emergencyBuffer: 0,
    );
    expect(await LegacyBudgetImporter(db).importOnce(), isNull);
  });
}
