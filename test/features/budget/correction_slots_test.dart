import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/correction_slots.dart';

void main() {
  final nine = DateTime(2026, 12, 2, 9);
  final noon = DateTime(2026, 12, 2, 12);

  test('finds the corrections of a day, in order', () {
    final events = <BudgetEvent>[
      BalanceCorrectionEvent(id: 2, at: noon, actualBalance: 1),
      ExpenseEvent(id: 3, at: DateTime(2026, 12, 2, 10), amount: 1),
      BalanceCorrectionEvent(id: 1, at: nine, actualBalance: 1),
      BalanceCorrectionEvent(
        id: 4,
        at: DateTime(2026, 12, 3, 9),
        actualBalance: 1,
      ),
    ];
    expect(correctionTimesOn(events, DateTime(2026, 12, 2)), [nine, noon]);
    expect(correctionTimesOn(events, DateTime(2026, 12, 1)), isEmpty);
  });

  test('places an entry before, between or after corrections', () {
    final times = [nine, noon];
    expect(timeAmongCorrections(times, 0), DateTime(2026, 12, 2, 8, 59, 59));
    expect(timeAmongCorrections(times, 1), DateTime(2026, 12, 2, 10, 30));
    expect(timeAmongCorrections(times, 2), DateTime(2026, 12, 2, 12, 0, 1));
  });

  test('never moves an entry to the previous day', () {
    final midnight = DateTime(2026, 12, 2);
    expect(timeAmongCorrections([midnight], 0), midnight);
  });
}
