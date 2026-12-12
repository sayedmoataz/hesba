import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:hesba/features/budget/domain/expense_date_rule.dart';
import 'package:hesba/features/budget/presentation/cubit/budget_cubit.dart';

DateTime dec(int day, [int hour = 10]) => DateTime(2026, 12, day, hour);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late DriftBudgetRepository repo;
  late BudgetCubit cubit;
  var now = dec(1);

  setUp(() {
    now = dec(1);
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftBudgetRepository(db, clock: () => now);
    cubit = BudgetCubit(repo, clock: () => now, refreshAtMidnight: false);
  });
  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  Future<BudgetState> settled() async {
    await pumpEventQueue();
    return cubit.state;
  }

  test('no cycle, then active, then ended after the salary date', () async {
    cubit.start();
    expect((await settled()).status, BudgetStatus.noCycle);

    await cubit.createCycle(
      startDate: dec(1),
      salaryDate: dec(21),
      openingBalance: 800000,
      emergencyBuffer: 0,
      commitments: const [],
    );
    var state = await settled();
    expect(state.status, BudgetStatus.active);
    expect(state.today!.canSpend, 40000);

    now = dec(21);
    cubit.refresh();
    state = cubit.state;
    expect(state.status, BudgetStatus.ended);
    expect(state.rollover!.leftover, 800000);
  });

  test('expense time is the clock time on the chosen day', () async {
    cubit.start();
    await cubit.createCycle(
      startDate: dec(1),
      salaryDate: dec(21),
      openingBalance: 800000,
      emergencyBuffer: 0,
      commitments: const [],
    );
    now = DateTime(2026, 12, 3, 14, 30);
    await cubit.addExpense(amount: 100, day: DateTime(2026, 12, 2));
    final expense = (await repo.loadActive())!.expenses.single;
    expect(expense.at, DateTime(2026, 12, 2, 14, 30));

    // Editing on the same day keeps the original time.
    now = DateTime(2026, 12, 3, 20);
    await cubit.updateExpense(
      id: expense.id,
      originalAt: expense.at,
      amount: 200,
      day: DateTime(2026, 12, 2),
    );
    expect(
      (await repo.loadActive())!.expenses.single.at,
      DateTime(2026, 12, 2, 14, 30),
    );

    expect(
      await cubit.addExpense(amount: 1, day: DateTime(2026, 12, 4)),
      ExpenseDateError.inFuture,
    );
  });
}
