import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/budget/domain/affordability.dart';
import 'package:hesba/features/budget/domain/budget_calculator.dart';
import 'package:hesba/features/budget/domain/budget_cycle.dart';
import 'package:hesba/features/budget/domain/recurring.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  // Dec 29 to Jan 28 (salary Jan 29), 5,000 EGP free. Today is Jan 10, with
  // 19 days left and nothing spent.
  final replay = BudgetCalculator.replay(
    BudgetCycle(
      startDate: d(2026, 12, 29),
      salaryDate: d(2027, 1, 29),
      openingBalance: 600000,
      emergencyBuffer: 100000,
    ),
    const [],
    asOf: DateTime(2027, 1, 10, 9),
  );

  final rent = RecurringTemplate(
    id: 1,
    name: 'Rent',
    type: RecurringType.subscription,
    amount: 300000,
    dueDay: 1,
    firstDueMonth: d(2027, 1, 1),
    trackedFrom: d(2027, 1, 1),
  );
  final payout = StandalonePayout(
    id: 1,
    name: 'Gam3eya',
    amount: 200000,
    date: d(2027, 3, 5),
  );
  final snapshot = RecurringSnapshot(
    templates: [rent],
    standalonePayouts: [payout],
  );

  AffordabilityInput input({int monthly = 50000, DateTime? firstDue}) =>
      AffordabilityInput(
        monthlyAmount: monthly,
        months: 3,
        firstDue: firstDue ?? d(2027, 1, 20),
        expectedSalary: 900000,
        minimumDaily: 20000,
        salaryDay: 29,
      );

  test('salary day is clamped to the month', () {
    expect(
      AffordabilityCalculator.nextSalaryDate(d(2027, 1, 29), 29),
      d(2027, 2, 28),
    );
    expect(
      AffordabilityCalculator.nextSalaryDate(d(2027, 2, 28), 29),
      d(2027, 3, 29),
    );
    expect(
      AffordabilityCalculator.nextSalaryDate(d(2027, 12, 31), 31),
      d(2028, 1, 31),
    );
  });

  test('current cycle and every future cycle the installment touches', () {
    final result = AffordabilityCalculator.check(
      input(),
      replay: replay,
      recurring: snapshot,
      openCommitmentIds: const {},
    );
    final [now, feb, mar] = result.cycles;

    expect(now.isCurrent, isTrue);
    expect(now.days, 19);
    expect(now.dailyBefore, 500000 ~/ 19);
    expect(now.dailyAfter, 450000 ~/ 19);
    expect(now.levelAfter, AffordabilityLevel.ok);

    // Salary only: no buffer, no leftover. Rent on Feb 1.
    expect(feb.start, d(2027, 1, 29));
    expect(feb.salaryDate, d(2027, 2, 28));
    expect(feb.days, 30);
    expect(feb.money, 900000);
    expect(feb.commitments, 300000);
    expect(feb.payouts, 0);
    expect(feb.dailyBefore, 20000);
    expect(feb.dailyAfter, 550000 ~/ 30);
    expect(feb.levelBefore, AffordabilityLevel.ok);
    expect(feb.levelAfter, AffordabilityLevel.belowMinimum);

    // The payout on Mar 5 keeps it fine, but not without it.
    expect(mar.salaryDate, d(2027, 3, 29));
    expect(mar.days, 29);
    expect(mar.payouts, 200000);
    expect(mar.dailyBefore, 800000 ~/ 29);
    expect(mar.dailyAfter, 750000 ~/ 29);
    expect(mar.levelAfter, AffordabilityLevel.ok);
    expect(mar.dailyAfterWithoutPayouts, 550000 ~/ 29);
    expect(mar.levelAfterWithoutPayouts, AffordabilityLevel.belowMinimum);
    expect(mar.worst, AffordabilityLevel.belowMinimum);

    expect(result.worst, AffordabilityLevel.belowMinimum);
  });

  test('flags a cycle that goes negative', () {
    final result = AffordabilityCalculator.check(
      input(monthly: 800000),
      replay: replay,
      recurring: snapshot,
      openCommitmentIds: const {},
    );
    expect(result.cycles[0].levelAfter, AffordabilityLevel.negative);
    expect(result.cycles[1].levelAfter, AffordabilityLevel.negative);
    expect(result.cycles[1].dailyAfter, isNegative);
    expect(result.worst, AffordabilityLevel.negative);
  });

  test('a first payment after salary leaves the current cycle alone', () {
    final result = AffordabilityCalculator.check(
      input(firstDue: d(2027, 2, 10)),
      replay: replay,
      recurring: snapshot,
      openCommitmentIds: const {},
    );
    expect(result.cycles.length, 4);
    expect(result.cycles[0].dailyAfter, result.cycles[0].dailyBefore);
    expect(result.cycles.skip(1).every((c) => c.touched), isTrue);
  });

  test('an installment finishing in this cycle costs nothing later', () {
    final phone = RecurringTemplate(
      id: 2,
      name: 'Phone',
      type: RecurringType.installment,
      amount: 100000,
      dueDay: 15,
      firstDueMonth: d(2026, 12, 1),
      trackedFrom: d(2026, 12, 1),
      months: 2,
      alreadyPaid: 1,
    );
    final result = AffordabilityCalculator.check(
      input(),
      replay: replay,
      recurring: RecurringSnapshot(
        templates: [phone],
        occurrences: [
          TemplateOccurrence(
            commitmentId: 7,
            templateId: 2,
            dueDate: d(2027, 1, 15),
            paid: false,
          ),
        ],
      ),
      openCommitmentIds: const {7},
    );
    expect(result.cycles.skip(1).map((c) => c.commitments), [0, 0]);
  });

  test('a first due date before today is refused', () {
    expect(
      () => AffordabilityCalculator.check(
        input(firstDue: d(2027, 1, 5)),
        replay: replay,
        recurring: snapshot,
        openCommitmentIds: const {},
      ),
      throwsArgumentError,
    );
  });
}
