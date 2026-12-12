import '../../../core/date_only.dart';
import 'budget_event.dart';

/// Times of the balance corrections on [day], in order. An entry added to
/// such a day must say whether it happened before or after each of them,
/// because a correction states the actual balance at its moment.
List<DateTime> correctionTimesOn(Iterable<BudgetEvent> events, DateTime day) {
  final target = dateOnly(day);
  return [
    for (final e in events)
      if (e is BalanceCorrectionEvent && e.day == target) e.at,
  ]..sort();
}

/// A time for an entry placed in [slot] among [corrections] (sorted):
/// slot 0 is before the first, slot `corrections.length` after the last,
/// slot i in between corrections i-1 and i.
DateTime timeAmongCorrections(List<DateTime> corrections, int slot) {
  assert(corrections.isNotEmpty);
  assert(slot >= 0 && slot <= corrections.length);
  const second = Duration(seconds: 1);
  if (slot == 0) {
    final first = corrections.first;
    final dayStart = DateTime(first.year, first.month, first.day);
    final before = first.subtract(second);
    return before.isBefore(dayStart) ? dayStart : before;
  }
  if (slot == corrections.length) return corrections.last.add(second);
  final a = corrections[slot - 1];
  final b = corrections[slot];
  final middle = a.add(Duration(seconds: b.difference(a).inSeconds ~/ 2));
  return middle == a ? a.add(second) : middle;
}
