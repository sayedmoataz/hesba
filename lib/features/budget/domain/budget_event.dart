import '../../../core/date_only.dart';
import 'budget_cycle.dart';

/// Something that happened during a cycle. Events are the only thing stored
/// besides the cycle itself; replaying them gives daily and pot.
///
/// Events are ordered by [at], then by [id] (insertion order), so same-day
/// order is well defined. The calendar day of [at] is the day the event belongs to, which
/// may be in the past (backdated expenses).
sealed class BudgetEvent {
  const BudgetEvent({required this.id, required this.at});

  final int id;
  final DateTime at;

  DateTime get day => dateOnly(at);
}

class ExpenseEvent extends BudgetEvent {
  const ExpenseEvent({
    required super.id,
    required super.at,
    required this.amount,
    this.note,
    this.categoryId,
  }) : assert(amount >= 0);

  final int amount;
  final String? note;

  /// What it was for; optional.
  final int? categoryId;
}

/// A reserved commitment was paid. If [paidAmount] differs from what was
/// reserved, the difference goes into (paid less) or out of (paid more) the pot.
class CommitmentPaidEvent extends BudgetEvent {
  const CommitmentPaidEvent({
    required super.id,
    required super.at,
    required this.commitmentId,
    required this.paidAmount,
  }) : assert(paidAmount >= 0);

  final int commitmentId;
  final int paidAmount;
}

/// A commitment added after the cycle started. Its amount is reserved out of
/// the pot on that day.
class CommitmentAddedEvent extends BudgetEvent {
  const CommitmentAddedEvent({
    required super.id,
    required super.at,
    required this.commitment,
  });

  final ReservedCommitment commitment;
}

/// An unpaid commitment was removed. Its reserved money goes into the pot on
/// that day, the same as paying 0. Earlier days are not rewritten.
class CommitmentRemovedEvent extends BudgetEvent {
  const CommitmentRemovedEvent({
    required super.id,
    required super.at,
    required this.commitmentId,
  });

  final int commitmentId;
}

enum IncomeMode {
  /// The whole amount goes into the pot.
  addToPot,

  /// Spread over the days left, today included. Rounding leftover stays in
  /// "remaining", never in the pot.
  spreadOverDays,

  /// Kept in the emergency buffer: balance and buffer grow by the same
  /// amount, so daily doesn't change. Used for a gam3eya payout.
  addToBuffer,
}

class ExtraIncomeEvent extends BudgetEvent {
  const ExtraIncomeEvent({
    required super.id,
    required super.at,
    required this.amount,
    required this.mode,
    this.templateId,
    this.payoutId,
  }) : assert(amount >= 0);

  final int amount;
  final IncomeMode mode;

  /// Set when this is a gam3eya payout: the recurring template it came from.
  final int? templateId;

  /// Set when this is a standalone (imported) payout.
  final int? payoutId;

  bool get isPayout => templateId != null || payoutId != null;
}

/// The user says how much money they really have. The difference from the
/// expected balance (which includes earlier corrections) goes into or out of
/// the pot.
class BalanceCorrectionEvent extends BudgetEvent {
  const BalanceCorrectionEvent({
    required super.id,
    required super.at,
    required this.actualBalance,
  });

  final int actualBalance;
}

/// The next salary date moved. From this event's day on, the plan is
/// re-split over the new days left; past days are not rewritten.
class SalaryDateChangedEvent extends BudgetEvent {
  SalaryDateChangedEvent({
    required super.id,
    required super.at,
    required DateTime newSalaryDate,
  }) : newSalaryDate = dateOnly(newSalaryDate);

  final DateTime newSalaryDate;
}

/// Bought with a credit card. It counts against the day like cash, but cash
/// doesn't move: the amount is reserved as the card's due. Fees and
/// interest are entered the same way.
class CardPurchaseEvent extends BudgetEvent {
  const CardPurchaseEvent({
    required super.id,
    required super.at,
    required this.cardId,
    required this.amount,
    this.note,
    this.categoryId,
  }) : assert(amount >= 0);

  final int cardId;
  final int amount;
  final String? note;

  /// What it was for; optional.
  final int? categoryId;
}

/// Money paid to a card. Not an expense: cash and the card's due both go
/// down, so the plan doesn't change.
class CardPaymentEvent extends BudgetEvent {
  const CardPaymentEvent({
    required super.id,
    required super.at,
    required this.cardId,
    required this.amount,
  }) : assert(amount >= 0);

  final int cardId;
  final int amount;
}
