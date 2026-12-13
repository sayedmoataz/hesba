import 'budget_calculator.dart';
import 'budget_cycle.dart';
import 'budget_event.dart';
import 'category.dart';
import 'cycle_rollover.dart';
import 'expense_date_rule.dart';
import 'json_import.dart';
import 'recurring.dart';

/// A commitment as stored, with its title.
class StoredCommitment {
  const StoredCommitment({
    required this.id,
    required this.title,
    required this.amount,
    required this.fromStart,
    this.carriedFromId,
    this.templateId,
    this.dueDate,
    this.sequence,
    this.sequenceTotal,
    this.skipped = false,
    this.cardId,
    this.slot,
  });

  final int id;
  final String title;
  final int amount;

  /// False when it was added after the cycle started.
  final bool fromStart;

  /// The previous cycle's commitment this one was carried over from.
  final int? carriedFromId;

  /// Set for a due date of a recurring template.
  final int? templateId;
  final DateTime? dueDate;

  /// "3 of 12" for installments and gam3eyas.
  final int? sequence;
  final int? sequenceTotal;

  /// Removed at cycle setup; never part of the budget.
  final bool skipped;

  /// A month of a card installment: it becomes card due on [dueDate].
  final int? cardId;

  /// The template row it is: first of the row's original month.
  final DateTime? slot;
}

class NewCommitment {
  const NewCommitment({
    required this.title,
    required this.amount,
    this.templateId,
    this.dueDate,
    this.sequence,
    this.sequenceTotal,
    this.cardId,
    this.slot,
  });

  /// A template's due date, with the amount the user may have changed.
  NewCommitment.due(DueCommitment due, {int? amount})
    : title = due.title,
      amount = amount ?? due.amount,
      templateId = due.templateId,
      dueDate = due.dueDate,
      sequence = due.sequence,
      sequenceTotal = due.sequenceTotal,
      cardId = due.cardId,
      slot = due.slot;

  final String title;
  final int amount;
  final int? templateId;
  final DateTime? dueDate;
  final int? sequence;
  final int? sequenceTotal;
  final int? cardId;

  /// The template row it is (first of its original month); defaults to
  /// the due date's month.
  final DateTime? slot;
}

/// What the user enters for a recurring template.
class TemplateInput {
  const TemplateInput({
    required this.name,
    required this.type,
    required this.amount,
    required this.dueDay,
    required this.firstDueMonth,
    this.months,
    this.alreadyPaid = 0,
    this.payoutMonth,
    this.payoutAmount,
    this.payoutAlreadyReceived = false,
  });

  final String name;
  final RecurringType type;
  final int amount;
  final int dueDay;
  final DateTime firstDueMonth;
  final int? months;
  final int alreadyPaid;
  final DateTime? payoutMonth;
  final int? payoutAmount;
  final bool payoutAlreadyReceived;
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

  /// A recurring template's fields don't fit its type.
  invalidTemplate,

  /// The gam3eya payout was already received.
  payoutReceived,

  /// A card payment above what the card is owed.
  overpaysCard,

  /// A card installment month: the bank charges it whatever the cycle
  /// says, so it can't be removed, skipped or re-priced.
  paidThroughCard,

  /// A category name that is empty or too long, a missing or deleted
  /// category, or a reminder time or weekdays out of range.
  invalidCategory,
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
  /// It may not start before the current cycle's salary date. [skipped] are
  /// template due dates the user removed from the cycle: they are kept, so
  /// the month isn't offered again, but never reserved.
  Future<int> createCycle({
    required DateTime startDate,
    required DateTime salaryDate,
    required int openingBalance,
    required int emergencyBuffer,
    List<NewCommitment> commitments = const [],
    List<NewCommitment> skipped = const [],
    Map<int, int> cardDues = const {},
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
    List<NewCommitment> skipped = const [],
    Map<int, int>? cardDues,
  });

  /// Throws [ExpenseDateException] unless [at] is inside the active cycle and
  /// not in the future.
  Future<int> addExpense({
    required int amount,
    required DateTime at,
    String? note,
    int? categoryId,
  });

  Future<void> updateExpense(
    int id, {
    required int amount,
    required DateTime at,
    String? note,
    int? categoryId,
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

  // -------------------------------------------------------------- recurring

  /// Templates and what every cycle did with them.
  Future<RecurringSnapshot> loadRecurring();

  /// Adds a template. While a cycle is running, its due dates from [at]'s
  /// day up to the salary date are added to that cycle, reserved out of the
  /// pot. Returns the template's id.
  Future<int> addTemplate(TemplateInput input, {required DateTime at});

  /// Changes a template for future cycles. Its type can't change.
  Future<void> updateTemplate(int id, TemplateInput input);

  /// No more due dates. Commitments already in a cycle stay.
  Future<void> endTemplate(int id);

  /// Records a payout as income of the active cycle: a gam3eya template's
  /// ([templateId]) or a standalone one ([payoutId]).
  Future<int> receivePayout({
    int? templateId,
    int? payoutId,
    required int amount,
    required IncomeMode mode,
    required DateTime at,
  });

  /// Changes an unpaid row of [templateId]'s schedule ([slot]: first of
  /// its original month) to [amount] on [dueDate]. The row stays the same
  /// row wherever it moves, so installment counts hold. A row in the
  /// running cycle moves its reserved money on [at]: out of the cycle it
  /// goes back to the pot; into it, it is reserved from the pot. Throws
  /// [BudgetStorageError.paidThroughCard] for a card installment and
  /// [BudgetStorageError.commitmentClosed] for a paid row.
  Future<void> editScheduleRow(
    int templateId,
    DateTime slot, {
    required int amount,
    required DateTime dueDate,
    required DateTime at,
  });

  /// Marks a row of [templateId]'s schedule paid on [at]. A row not in the
  /// running cycle yet is pulled into it first. [outside]: paid outside
  /// this balance, so no cash moves and its reserved money is freed;
  /// otherwise [amount] (default: the row's) is paid from the balance like
  /// Pay. Either way the row is never reserved or expected again. Returns
  /// the payment's id.
  Future<int> markRowPaid(
    int templateId,
    DateTime slot, {
    required bool outside,
    int? amount,
    required DateTime at,
  });

  /// Undoes marking row [slot] of [templateId] paid, either way: the
  /// payment is deleted, so the money and the reservation are back as they
  /// were. A row that marking paid had pulled into the cycle leaves it
  /// again. Throws readOnlyCycle when the payment is in a closed cycle,
  /// notFound when the row isn't paid in Hesba.
  Future<void> undoRowPaid(int templateId, DateTime slot);

  /// Undoes receiving gam3eya [templateId]'s payout (its linked imported
  /// payout too). Throws like [undoRowPaid].
  Future<void> undoPayout(int templateId);

  /// Links an imported payout to gam3eya [templateId] (null unlinks): it
  /// becomes that gam3eya's payout, with its own amount and date.
  Future<void> linkPayout(int payoutId, int? templateId);

  /// Imports a file's templates and payouts into the running cycle. Items
  /// already imported (same id) are left alone. [uncheckedIds] are items
  /// the user unchecked: a future one is not imported; one dated before
  /// [at]'s day is imported with that month marked as handled. A checked
  /// one dated before today goes into the cycle as unpaid now.
  Future<ImportResult> importFile(
    ImportFile file, {
    required Set<String> uncheckedIds,
    required DateTime at,
  });

  /// Salary day and expected salary saved by an import.
  Future<SalaryHints> loadSalaryHints();

  /// The card the last quick-add expense was paid with; null for cash or
  /// when nothing was saved yet.
  Future<int?> loadLastCardId();

  /// Remembers how the last quick-add expense was paid (null: cash).
  Future<void> saveLastCardId(int? cardId);

  /// Remembers what the user typed in "Can I afford it?". Null leaves a
  /// value as it is.
  Future<void> saveSalaryHints({int? expectedSalary, int? minimumDaily});

  // ------------------------------------------------------------ credit cards

  Future<int> addCard({
    required String name,
    required int statementDay,
    required int dueDay,
  });

  Future<void> updateCard(
    int id, {
    required String name,
    required int statementDay,
    required int dueDay,
  });

  /// A purchase (or fee) on a card: counts against [at]'s day, cash stays.
  Future<int> addCardPurchase({
    required int cardId,
    required int amount,
    required DateTime at,
    String? note,
    int? categoryId,
  });

  // -------------------------------------------------------------- categories

  /// Every category, archived ones too, in their order.
  Future<List<ExpenseCategory>> loadCategories();

  /// Throws [BudgetStorageException] with invalidCategory for an empty or too
  /// long [name].
  Future<int> addCategory({required String name, int? usualAmount});

  /// A null [name] keeps a preset's own (translated) name.
  Future<void> updateCategory(int id, {String? name, int? usualAmount});

  /// Archives the category and deletes its reminders.
  Future<void> deleteCategory(int id);

  Future<List<CategoryReminder>> loadCategoryReminders();

  Future<int> addCategoryReminder({
    required int categoryId,
    required int minuteOfDay,
    required int weekdays,
  });

  Future<void> updateCategoryReminder(
    int id, {
    required int categoryId,
    required int minuteOfDay,
    required int weekdays,
  });

  Future<void> deleteCategoryReminder(int id);

  /// Pays part or all of what the card is owed now.
  Future<int> payCard({
    required int cardId,
    required int amount,
    required DateTime at,
  });

  /// A purchase split into [months] installments of [monthlyAmount]. It
  /// doesn't count against today: each month is a reserved commitment until
  /// the card's next statement days, then it becomes card due.
  Future<int> addCardInstallment({
    required int cardId,
    required String name,
    required int monthlyAmount,
    required int months,
    required DateTime at,
  });
}

class ImportResult {
  const ImportResult({required this.imported, required this.alreadyThere});

  final int imported;
  final int alreadyThere;
}

class SalaryHints {
  const SalaryHints({this.salaryDay, this.expectedSalary, this.minimumDaily});

  final int? salaryDay;

  /// Piasters.
  final int? expectedSalary;

  /// Piasters a day: the last minimum used in "Can I afford it?".
  final int? minimumDaily;
}

/// The key of an import item among unchecked ids: templates and payouts
/// may share ids in the file.
String importKey(ImportItem item) =>
    '${item is ImportPayoutItem ? 'p' : 't'}:${item.externalId}';
