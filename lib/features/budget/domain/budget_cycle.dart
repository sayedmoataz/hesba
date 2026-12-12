import '../../../core/date_only.dart';

/// A commitment whose money is set aside from the first day of the cycle.
class ReservedCommitment {
  const ReservedCommitment({required this.id, required this.amount});

  final String id;

  /// Reserved amount in piasters.
  final int amount;

  @override
  bool operator ==(Object other) =>
      other is ReservedCommitment && other.id == id && other.amount == amount;

  @override
  int get hashCode => Object.hash(id, amount);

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

  DateTime get lastDay => salaryDate.subtract(const Duration(days: 1));

  /// Days in the cycle, start day included, salary day excluded.
  int get days => daysBetween(startDate, salaryDate);

  int get reservedCommitments =>
      commitments.fold(0, (sum, c) => sum + c.amount);

  /// balance - unpaid commitments - emergency buffer.
  int get available => openingBalance - reservedCommitments - emergencyBuffer;
}
