import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/budget/domain/budget_calculator.dart';
import 'package:hesba/features/budget/domain/budget_cycle.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/cycle_rollover.dart';

DateTime dec(int day) => DateTime(2026, 12, day, 12);

/// 5 days (Dec 1..5, salary Dec 6). Balance 600000, rent 50000 reserved,
/// buffer 50000, so 500000 available and 100000 a day.
BudgetCycle fiveDays() => BudgetCycle(
  startDate: dec(1),
  salaryDate: dec(6),
  openingBalance: 600000,
  emergencyBuffer: 50000,
  commitments: const [ReservedCommitment(id: rentId, amount: 50000)],
);

BudgetReplay finish(List<int> dailySpends) =>
    BudgetCalculator.replay(fiveDays(), [
      for (var i = 0; i < dailySpends.length; i++)
        ExpenseEvent(id: i, at: dec(i + 1), amount: dailySpends[i]),
    ], asOf: dec(6));

const rentId = 1;

void main() {
  test('leftover goes to the next buffer; unpaid commitment carries over', () {
    final r = finish([90000, 90000, 90000, 90000, 90000]);
    expect(r.isFinished, isTrue);

    final plan = CycleRolloverPlanner.plan(r);
    expect(plan.startDate, DateTime.utc(2026, 12, 6));
    expect(plan.moneyHeld, 150000);
    expect(plan.leftover, 50000);
    expect(plan.suggestedBuffer, 100000);
    expect(plan.carriedCommitments, [
      const ReservedCommitment(id: rentId, amount: 50000),
    ]);
  });

  test('the new opening balance already holds the leftover; the buffer is '
      'reserved out of it, not added on top', () {
    final plan = CycleRolloverPlanner.plan(
      finish([90000, 90000, 90000, 90000, 90000]),
    );
    const salary = 1000000;
    final next = plan.nextCycle(
      salaryDate: DateTime(2027, 1, 6),
      openingBalance: plan.moneyHeld + salary,
    );
    expect(next.emergencyBuffer, 100000);
    expect(next.reservedCommitments, 50000);
    // Everything that was not spent is kept aside; the salary is the plan.
    expect(next.available, salary);
    expect(next.days, 31);
  });

  test('a deleted unpaid commitment becomes leftover', () {
    final plan = CycleRolloverPlanner.plan(
      finish([90000, 90000, 90000, 90000, 90000]),
      deletedCommitmentIds: {rentId},
    );
    expect(plan.carriedCommitments, isEmpty);
    expect(plan.leftover, 100000);
    expect(plan.suggestedBuffer, 150000);
  });

  test('a paid commitment does not carry over', () {
    final r = BudgetCalculator.replay(fiveDays(), [
      CommitmentPaidEvent(
        id: 100,
        at: dec(2),
        commitmentId: rentId,
        paidAmount: 50000,
      ),
    ], asOf: dec(6));
    final plan = CycleRolloverPlanner.plan(r);
    expect(plan.carriedCommitments, isEmpty);
    expect(plan.leftover, 500000);
  });

  test('overspending into the buffer shrinks it, never below 0', () {
    final partly = CycleRolloverPlanner.plan(
      finish([100000, 100000, 100000, 100000, 120000]),
    );
    expect(partly.leftover, -20000);
    expect(partly.suggestedBuffer, 30000);

    final fully = CycleRolloverPlanner.plan(
      finish([100000, 100000, 100000, 100000, 180000]),
    );
    expect(fully.leftover, -80000);
    expect(fully.suggestedBuffer, 0);
  });

  test('rollover needs a finished cycle', () {
    final r = BudgetCalculator.replay(fiveDays(), const [], asOf: dec(3));
    expect(() => CycleRolloverPlanner.plan(r), throwsStateError);
  });

  test('the user can override the suggested buffer', () {
    final plan = CycleRolloverPlanner.plan(finish([0, 0, 0, 0, 0]));
    final next = plan.nextCycle(
      salaryDate: DateTime(2027, 1, 6),
      openingBalance: plan.moneyHeld + 1000000,
      emergencyBuffer: 200000,
    );
    expect(next.emergencyBuffer, 200000);
    expect(next.available, plan.moneyHeld + 1000000 - 50000 - 200000);
  });
}
