import 'budget_calculator.dart';
import 'budget_cycle.dart';
import 'budget_event.dart';
import 'cycle_rollover.dart';
import 'expense_date_rule.dart';

/// A commitment as stored, with its title.
class StoredCommitment {
  const StoredCommitment({
    required this.id,
    required this.title,
    required this.amount,
    required this.fromStart,
    this.carriedFromId,
  });

  final int id;
  final String title;
  final int amount;

  /// False when it was added after the cycle started.
  final bool fromStart;

  /// The previous cycle's commitment this one was carried over from.
  final int? carriedFromId;
}

class NewCommitment {
  const NewCommitment({required this.title, required this.amount});

  final String title;
  final int amount;
}

/// A stored cycle with everything needed to replay it.
class CycleRecord {
  const CycleRecord({
    required this.id,
    required this.cycle,
    required this.commitments,
    required this.events,
  });

  final int id;
  final BudgetCycle cycle;

  /// Every commitment of the cycle, including ones added or removed later.
  final List<StoredCommitment> commitments;

  /// Ordered by time, then id.
  final List<BudgetEvent> events;

  BudgetReplay replay(DateTime asOf) =>
      BudgetCalculator.replay(cycle, events, asOf: asOf);

  List<ExpenseEvent> get expenses => events.whereType<ExpenseEvent>().toList();
}

enum BudgetStorageError {
  /// No cycle has been set up yet.
  noActiveCycle,

  /// The record belongs to an older cycle, which is read-only.
  readOnlyCycle,

  /// No such expense or commitment in the active cycle.
  notFound,

  /// The commitment was already paid or removed.
  commitmentClosed,

  /// Amounts can't be negative.
  negativeAmount,

  /// Payments and income must be above zero.
  zeroAmount,

  /// Only expenses, payments, income and corrections can be deleted.
  notDeletable,

  /// A new cycle must start on or after the previous one's salary date.
  overlapsPreviousCycle,

  /// The active cycle hasn't reached its salary date yet.
  cycleNotFinished,
}

class BudgetStorageException implements Exception {
  const BudgetStorageException(this.error);

  final BudgetStorageError error;

  @override
  String toString() => 'BudgetStorageException($error)';
}

class ExpenseDateException implements Exception {
  const ExpenseDateException(this.error);

  final ExpenseDateError error;

  @override
  String toString() => 'ExpenseDateException($error)';
}

/// Stores cycles and dated events. Changes always go to the active cycle
/// (the one with the latest start date); older cycles are read-only.
abstract interface class BudgetRepository {
  Future<CycleRecord?> loadActive();

  /// Emits the active cycle now and after every change.
  Stream<CycleRecord?> watchActive();

  /// Every cycle, newest first.
  Future<List<CycleRecord>> loadAll();

  /// Stores a new cycle, which becomes the active one. Returns its id.
  /// It may not start before the current cycle's salary date.
  Future<int> createCycle({
    required DateTime startDate,
    required DateTime salaryDate,
    required int openingBalance,
    required int emergencyBuffer,
    List<NewCommitment> commitments = const [],
  });

  /// Fixes a typo in the active cycle's setup. The whole cycle is replayed
  /// with the new values from day 1.
  Future<void> fixCycleSetup({int? openingBalance, int? emergencyBuffer});

  /// Starts the next cycle from a [CycleRollover] of the active one, carrying
  /// its unpaid commitments over. [startDate] defaults to the old salary
  /// date and may not be before it. Returns the new cycle's id.
  Future<int> startNextCycle({
    required CycleRollover rollover,
    DateTime? startDate,
    required DateTime salaryDate,
    required int openingBalance,
    required int emergencyBuffer,
    List<NewCommitment> newCommitments = const [],
  });

  /// Throws [ExpenseDateException] unless [at] is inside the active cycle and
  /// not in the future.
  Future<int> addExpense({
    required int amount,
    required DateTime at,
    String? note,
  });

  Future<void> updateExpense(
    int id, {
    required int amount,
    required DateTime at,
    String? note,
  });

  Future<void> deleteExpense(int id);

  /// Deletes an expense, payment, income or correction of the active cycle.
  /// Deleting a payment makes the bill unpaid again.
  Future<void> deleteEntry(int id);

  /// Throws [ExpenseDateException] unless [at] is inside the active cycle,
  /// not in the future, and not before the bill was added.
  Future<int> payCommitment(
    int commitmentId, {
    required int paidAmount,
    required DateTime at,
  });

  /// Adds a commitment on [at]; its amount is reserved out of the pot.
  /// Returns the commitment's id.
  Future<int> addCommitment({
    required String title,
    required int amount,
    required DateTime at,
  });

  /// Removes an unpaid commitment on [at]; its money goes into the pot.
  /// The row is kept so earlier days replay the same.
  Future<int> removeCommitment(int commitmentId, {required DateTime at});

  /// Throws [ExpenseDateException] unless [at] is inside the active cycle
  /// and not in the future.
  Future<int> addIncome({
    required int amount,
    required IncomeMode mode,
    required DateTime at,
  });

  Future<int> correctBalance({
    required int actualBalance,
    required DateTime at,
  });

  Future<int> changeSalaryDate({
    required DateTime newSalaryDate,
    required DateTime at,
  });
}
