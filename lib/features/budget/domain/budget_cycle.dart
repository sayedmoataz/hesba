import '../../../core/date_only.dart';

/// A commitment whose money is set aside from the first day of the cycle.
class ReservedCommitment {
  const ReservedCommitment({
    required this.id,
    required this.amount,
    this.cardId,
    this.dueDate,
  });

  final int id;

  /// Reserved amount in piasters.
  final int amount;

  /// Set for a month of a card installment: on [dueDate] the amount stops
  /// being a reserved commitment and becomes that card's due.
  final int? cardId;
  final DateTime? dueDate;

  @override
  bool operator ==(Object other) =>
      other is ReservedCommitment &&
      other.id == id &&
      other.amount == amount &&
      other.cardId == cardId &&
      other.dueDate == dueDate;

  @override
  int get hashCode => Object.hash(id, amount, cardId, dueDate);

  @override
  String toString() => 'ReservedCommitment($id, $amount)';
}

/// What the user entered when the cycle started. Everything that happens
/// afterwards is a [BudgetEvent]; daily and pot are never stored.
class BudgetCycle {
  BudgetCycle({
    required DateTime startDate,
    required DateTime salaryDate,
    required this.openingBalance,
    required this.emergencyBuffer,
    this.commitments = const [],
    this.cardDues = const {},
  }) : startDate = dateOnly(startDate),
       salaryDate = dateOnly(salaryDate) {
    if (!this.salaryDate.isAfter(this.startDate)) {
      throw ArgumentError.value(
        salaryDate,
        'salaryDate',
        'must be after the start date',
      );
    }
    if (emergencyBuffer < 0) {
      throw ArgumentError.value(emergencyBuffer, 'emergencyBuffer');
    }
    if (cardDues.values.any((d) => d < 0)) {
      throw ArgumentError.value(cardDues, 'cardDues');
    }
    final ids = commitments.map((c) => c.id).toSet();
    if (ids.length != commitments.length) {
      throw ArgumentError.value(commitments, 'commitments', 'duplicate ids');
    }
  }

  /// First day of the cycle (date only).
  final DateTime startDate;

  /// Next salary day. The cycle's last day is the day before it.
  final DateTime salaryDate;

  /// All the money the user has on [startDate], in piasters.
  final int openingBalance;

  /// Money kept aside, never part of the daily plan.
  final int emergencyBuffer;

  /// Commitments not yet paid, reserved from the start.
  final List<ReservedCommitment> commitments;

  /// Card debt at the start (carried or entered at setup), by card id.
  /// Reserved like a commitment until paid.
  final Map<int, int> cardDues;

  DateTime get lastDay => salaryDate.subtract(const Duration(days: 1));

  /// Days in the cycle, start day included, salary day excluded.
  int get days => daysBetween(startDate, salaryDate);

  int get reservedCommitments =>
      commitments.fold(0, (sum, c) => sum + c.amount);

  int get openingCardDue => cardDues.values.fold(0, (sum, d) => sum + d);

  /// balance - unpaid commitments - card due - emergency buffer.
  int get available =>
      openingBalance - reservedCommitments - openingCardDue - emergencyBuffer;
}
