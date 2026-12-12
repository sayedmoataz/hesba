import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/reminder_rule.dart';

DateTime dec(int day, [int hour = 12, int minute = 0]) =>
    DateTime(2026, 12, day, hour, minute);

void main() {
  test('only expenses and card purchases count as logged', () {
    final events = <BudgetEvent>[
      ExtraIncomeEvent(
        id: 1,
        at: dec(2),
        amount: 100,
        mode: IncomeMode.addToPot,
      ),
      CardPaymentEvent(id: 2, at: dec(2), cardId: 1, amount: 100),
      ExpenseEvent(id: 3, at: dec(3, 23, 59), amount: 100),
      CardPurchaseEvent(id: 4, at: dec(4, 0, 1), cardId: 1, amount: 100),
    ];
    expect(ReminderRule.loggedOn(events, dec(2)), isFalse);
    expect(ReminderRule.loggedOn(events, dec(3)), isTrue);
    expect(ReminderRule.loggedOn(events, dec(4)), isTrue);
    expect(ReminderRule.loggedOn(events, dec(5)), isFalse);
  });

  test('next reminder: today unless logged or already past', () {
    const nine = 21 * 60;
    expect(
      ReminderRule.next(now: dec(3, 18), minuteOfDay: nine, loggedToday: false),
      dec(3, 21),
    );
    expect(
      ReminderRule.next(now: dec(3, 18), minuteOfDay: nine, loggedToday: true),
      dec(4, 21),
    );
    expect(
      ReminderRule.next(now: dec(3, 22), minuteOfDay: nine, loggedToday: false),
      dec(4, 21),
    );
    // Month end.
    expect(
      ReminderRule.next(now: dec(31, 22), minuteOfDay: 30, loggedToday: false),
      DateTime(2027, 1, 1, 0, 30),
    );
  });
}
