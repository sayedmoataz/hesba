import 'package:equatable/equatable.dart';

import '../../../core/date_only.dart';
import 'commitment.dart';

/// One salary-to-salary period.
class Cycle extends Equatable {
  const Cycle({
    this.id,
    required this.startingBalancePiasters,
    required this.startDate,
    DateTime? balanceRecordedOn,
    required this.nextSalaryDate,
    required this.emergencyBufferPiasters,
    this.savingsPotPiasters = 0,
    this.commitments = const [],
  }) : balanceRecordedOn = balanceRecordedOn ?? startDate;

  final int? id;

  /// Money in hand when the cycle was set up.
  final int startingBalancePiasters;

  /// Day the cycle was set up (date only).
  final DateTime startDate;

  /// Day [startingBalancePiasters] was entered or last corrected (date only).
  /// Expenses on or after this day count against the balance.
  final DateTime balanceRecordedOn;

  /// Day the next salary is expected (date only).
  final DateTime nextSalaryDate;

  /// Money the user never wants to touch.
  final int emergencyBufferPiasters;

  /// Unspent allowance carried forward within this cycle. Starts at 0.
  /// Owned and updated by the daily allowance logic, not by setup.
  final int savingsPotPiasters;

  final List<Commitment> commitments;

  int get unpaidCommitmentsPiasters => commitments
      .where((c) => !c.isPaid)
      .fold(0, (sum, c) => sum + c.amountPiasters);

  /// Balance minus unpaid commitments and the emergency buffer.
  /// Can be negative when the user is already short.
  int get spendablePiasters =>
      startingBalancePiasters -
      unpaidCommitmentsPiasters -
      emergencyBufferPiasters;

  /// Days left including [today], up to but not including salary day.
  /// Never less than 1 so the allowance stays defined on salary eve.
  int daysLeft(DateTime today) {
    final days = daysBetween(today, nextSalaryDate);
    return days < 1 ? 1 : days;
  }

  @override
  List<Object?> get props => [
    id,
    startingBalancePiasters,
    startDate,
    balanceRecordedOn,
    nextSalaryDate,
    emergencyBufferPiasters,
    savingsPotPiasters,
    commitments,
  ];
}
