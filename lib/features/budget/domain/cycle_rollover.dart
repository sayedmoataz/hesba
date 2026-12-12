import 'budget_calculator.dart';
import 'budget_cycle.dart';

/// Prefilled values for the next cycle. The user can edit all of them.
class CycleRollover {
  const CycleRollover({
    required this.startDate,
    required this.moneyHeld,
    required this.leftover,
    required this.suggestedBuffer,
    required this.carriedCommitments,
    this.carriedCardDues = const {},
  });

  /// The old salary date.
  final DateTime startDate;

  /// All the money the user should have at the end of the old cycle,
  /// leftover included. The new opening balance is this plus the salary:
  /// the carried buffer is reserved out of it, not added on top.
  final int moneyHeld;

  /// Unspent money at cycle end (negative if the buffer was used).
  final int leftover;

  /// max(0, old buffer + leftover).
  final int suggestedBuffer;

  /// Unpaid commitments, still reserved in the new cycle.
  final List<ReservedCommitment> carriedCommitments;

  /// Unpaid card dues, still reserved in the new cycle. Negative for a
  /// card in credit (paid more than it was owed): the credit carries too.
  final Map<int, int> carriedCardDues;

  /// Builds the next cycle from these values and the user's entries.
  BudgetCycle nextCycle({
    DateTime? startDate,
    required DateTime salaryDate,
    required int openingBalance,
    int? emergencyBuffer,
    List<ReservedCommitment> newCommitments = const [],
    Map<int, int>? cardDues,
  }) => BudgetCycle(
    startDate: startDate ?? this.startDate,
    salaryDate: salaryDate,
    openingBalance: openingBalance,
    emergencyBuffer: emergencyBuffer ?? suggestedBuffer,
    commitments: [...carriedCommitments, ...newCommitments],
    cardDues: cardDues ?? carriedCardDues,
  );
}

abstract final class CycleRolloverPlanner {
  /// Prepares the next cycle from a finished replay. Unpaid commitments carry
  /// over; those whose ids are in [deletedCommitmentIds] are dropped and their
  /// money counts as leftover.
  static CycleRollover plan(
    BudgetReplay finished, {
    Set<int> deletedCommitmentIds = const {},
  }) {
    if (!finished.isFinished) {
      throw StateError('The cycle has not ended yet');
    }
    final carried = finished.unpaidCommitments
        .where((c) => !deletedCommitmentIds.contains(c.id))
        .toList();
    final reserved = carried.fold(0, (sum, c) => sum + c.amount);
    final oldBuffer = finished.emergencyBuffer;
    final cardDues = {...finished.cardDues};
    final cardDue = cardDues.values.fold(0, (sum, d) => sum + d);
    final leftover = finished.balance - reserved - cardDue - oldBuffer;
    final buffer = oldBuffer + leftover;
    return CycleRollover(
      startDate: finished.salaryDate,
      moneyHeld: finished.balance,
      leftover: leftover,
      suggestedBuffer: buffer < 0 ? 0 : buffer,
      carriedCommitments: carried,
      carriedCardDues: cardDues,
    );
  }
}
