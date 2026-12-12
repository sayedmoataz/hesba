import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/budget/domain/budget_calculator.dart';
import 'package:hesba/features/budget/domain/budget_cycle.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/cycle_rollover.dart';
import 'package:hesba/features/budget/domain/recurring.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

RecurringTemplate template({
  int id = 1,
  RecurringType type = RecurringType.installment,
  int amount = 100000,
  int dueDay = 5,
  DateTime? firstDueMonth,
  DateTime? trackedFrom,
  int? months = 12,
  int alreadyPaid = 0,
  DateTime? payoutMonth,
  int? payoutAmount,
  bool payoutAlreadyReceived = false,
  bool ended = false,
}) => RecurringTemplate(
  id: id,
  name: 'T$id',
  type: type,
  amount: amount,
  dueDay: dueDay,
  firstDueMonth: firstDueMonth ?? d(2026, 12, 1),
  trackedFrom: trackedFrom ?? firstDueMonth ?? d(2026, 12, 1),
  months: months,
  alreadyPaid: alreadyPaid,
  payoutMonth: payoutMonth,
  payoutAmount: payoutAmount,
  payoutAlreadyReceived: payoutAlreadyReceived,
  ended: ended,
);

List<DueCommitment> due(
  List<RecurringTemplate> templates, {
  required DateTime from,
  required DateTime before,
  List<TemplateOccurrence> occurrences = const [],
  Set<int> open = const {},
}) => RecurringPlanner.due(
  RecurringSnapshot(templates: templates, occurrences: occurrences),
  from: from,
  before: before,
  openCommitmentIds: open,
);

void main() {
  group('due dates', () {
    test('the due day is clamped to the month length', () {
      final t = template(dueDay: 31);
      expect(t.dueDateIn(d(2027, 2, 1)), d(2027, 2, 28));
      expect(t.dueDateIn(d(2028, 2, 1)), d(2028, 2, 29));
      expect(t.dueDateIn(d(2027, 4, 1)), d(2027, 4, 30));
      expect(t.dueDateIn(d(2027, 1, 1)), d(2027, 1, 31));
    });

    test('every due date from the start up to the salary date', () {
      final result = due(
        [template(type: RecurringType.subscription, months: null)],
        from: d(2026, 12, 1),
        before: d(2027, 2, 6),
      );
      expect(result.map((r) => r.dueDate), [
        d(2026, 12, 5),
        d(2027, 1, 5),
        d(2027, 2, 5),
      ]);
      expect(result.first.sequence, isNull);
    });

    test('a due date on the salary day belongs to the next cycle', () {
      final t = template(dueDay: 25);
      expect(due([t], from: d(2026, 12, 1), before: d(2026, 12, 25)), isEmpty);
      expect(
        due([t], from: d(2026, 12, 25), before: d(2027, 1, 25)).single.dueDate,
        d(2026, 12, 25),
      );
    });

    test('nothing before the template is tracked', () {
      final t = template(trackedFrom: d(2026, 12, 10));
      expect(
        due([t], from: d(2026, 12, 1), before: d(2027, 1, 6)).single.dueDate,
        d(2027, 1, 5),
      );
    });

    test('an ended template adds nothing', () {
      expect(
        due(
          [template(ended: true)],
          from: d(2026, 12, 1),
          before: d(2027, 6, 1),
        ),
        isEmpty,
      );
    });
  });

  group('installments count payments', () {
    test('already paid counts in "3 of 12" and in the stop condition', () {
      final t = template(months: 4, alreadyPaid: 2);
      final result = due([t], from: d(2026, 12, 1), before: d(2027, 6, 1));
      expect(result.map((r) => r.sequence), [3, 4]);
      expect(result.map((r) => r.dueDate), [d(2026, 12, 5), d(2027, 1, 5)]);
      expect(result.first.sequenceTotal, 4);
    });

    test('fully paid before adding: nothing to prefill', () {
      final t = template(months: 3, alreadyPaid: 3);
      expect(due([t], from: d(2026, 12, 1), before: d(2027, 6, 1)), isEmpty);
      final snapshot = RecurringSnapshot(templates: [t]);
      expect(snapshot.isFinished(t), isTrue);
    });

    test('a removed month is not offered again and extends the plan', () {
      final t = template(months: 3);
      final history = [
        TemplateOccurrence(
          commitmentId: 1,
          templateId: 1,
          dueDate: d(2026, 12, 5),
          paid: true,
        ),
        // Removed in its cycle: handled, not counted.
        TemplateOccurrence(
          commitmentId: 2,
          templateId: 1,
          dueDate: d(2027, 1, 5),
          paid: false,
        ),
      ];
      final result = due(
        [t],
        from: d(2026, 12, 1),
        before: d(2027, 5, 1),
        occurrences: history,
      );
      expect(result.map((r) => r.dueDate), [d(2027, 2, 5), d(2027, 3, 5)]);
      expect(result.map((r) => r.sequence), [2, 3]);
    });

    test('a missed one that carries over still takes its place', () {
      final t = template(months: 2);
      final history = [
        TemplateOccurrence(
          commitmentId: 7,
          templateId: 1,
          dueDate: d(2026, 12, 5),
          paid: false,
        ),
      ];
      // Carried into the next cycle: the January one is the last.
      final carried = due(
        [t],
        from: d(2026, 12, 1),
        before: d(2027, 3, 1),
        occurrences: history,
        open: {7},
      );
      expect(carried.single.dueDate, d(2027, 1, 5));
      expect(carried.single.sequence, 2);
      // Dropped at rollover: two months still to come.
      final dropped = due(
        [t],
        from: d(2026, 12, 1),
        before: d(2027, 3, 1),
        occurrences: history,
      );
      expect(dropped.map((r) => r.dueDate), [d(2027, 1, 5), d(2027, 2, 5)]);
    });

    test('paid count includes payments made before Hesba', () {
      final t = template(months: 12, alreadyPaid: 2);
      final snapshot = RecurringSnapshot(
        templates: [t],
        occurrences: [
          TemplateOccurrence(
            commitmentId: 1,
            templateId: 1,
            dueDate: d(2026, 12, 5),
            paid: true,
          ),
        ],
      );
      expect(snapshot.paidCount(t), 3);
      expect(snapshot.isFinished(t), isFalse);
    });
  });

  group('gam3eya payout', () {
    RecurringTemplate gam3eya({
      bool alreadyReceived = false,
      DateTime? payoutMonth,
    }) => template(
      type: RecurringType.gam3eya,
      months: 10,
      payoutMonth: payoutMonth ?? d(2027, 1, 1),
      payoutAmount: 1000000,
      payoutAlreadyReceived: alreadyReceived,
    );

    test('expected once its date is inside the cycle', () {
      final t = gam3eya();
      final snapshot = RecurringSnapshot(templates: [t]);
      expect(
        RecurringPlanner.expectedPayouts(snapshot, before: d(2027, 1, 5)),
        isEmpty,
      );
      final expected = RecurringPlanner.expectedPayouts(
        snapshot,
        before: d(2027, 1, 6),
      ).single;
      expect(expected.date, d(2027, 1, 5));
      expect(expected.amount, 1000000);
    });

    test('not received by cycle end: still expected in later cycles', () {
      final snapshot = RecurringSnapshot(templates: [gam3eya()]);
      expect(
        RecurringPlanner.expectedPayouts(snapshot, before: d(2027, 3, 1)),
        hasLength(1),
      );
    });

    test('received, or already received before Hesba: not expected', () {
      final received = RecurringSnapshot(
        templates: [gam3eya()],
        receivedPayouts: {1},
      );
      final before = RecurringSnapshot(
        templates: [gam3eya(alreadyReceived: true)],
      );
      for (final s in [received, before]) {
        expect(
          RecurringPlanner.expectedPayouts(s, before: d(2027, 6, 1)),
          isEmpty,
        );
      }
    });
  });

  group('payout kept in the buffer', () {
    BudgetCycle cycle() => BudgetCycle(
      startDate: d(2026, 12, 1),
      salaryDate: d(2026, 12, 21),
      openingBalance: 900000,
      emergencyBuffer: 100000,
    );

    test('daily and can-spend do not change; the buffer grows', () {
      final events = [
        ExtraIncomeEvent(
          id: 1,
          at: DateTime.utc(2026, 12, 3, 9),
          amount: 500000,
          mode: IncomeMode.addToBuffer,
          templateId: 1,
        ),
      ];
      final without = BudgetCalculator.replay(
        cycle(),
        const [],
        asOf: d(2026, 12, 3),
      );
      final withPayout = BudgetCalculator.replay(
        cycle(),
        events,
        asOf: d(2026, 12, 3),
      );
      expect(withPayout.today!.canSpend, without.today!.canSpend);
      expect(withPayout.today!.daily, 40000);
      expect(withPayout.today!.pot, without.today!.pot);
      expect(withPayout.balance, 1400000);
      expect(withPayout.emergencyBuffer, 600000);
      expect(withPayout.remaining, without.remaining);
    });

    test('the next cycle suggests the bigger buffer', () {
      final finished = BudgetCalculator.replay(cycle(), [
        ExtraIncomeEvent(
          id: 1,
          at: DateTime.utc(2026, 12, 3, 9),
          amount: 500000,
          mode: IncomeMode.addToBuffer,
        ),
      ], asOf: d(2026, 12, 21));
      final rollover = CycleRolloverPlanner.plan(finished);
      // Nothing spent: leftover 800000 plus the buffer 600000.
      expect(rollover.leftover, 800000);
      expect(rollover.suggestedBuffer, 1400000);
      expect(rollover.moneyHeld, 1400000);
    });
  });
}
