import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Small app preferences (theme, language...) as key/value text.
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Budget cycles (schema v3). Only what the user entered at the start;
/// daily and pot are derived by replaying [BudgetEvents].
@DataClassName('BudgetCycleRow')
class BudgetCycles extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// First day of the cycle, date only (UTC midnight).
  DateTimeColumn get startDate => dateTime()();

  /// Salary date entered at setup, date only. Later changes are events.
  DateTimeColumn get salaryDate => dateTime()();
  IntColumn get openingBalance => integer()();
  IntColumn get emergencyBuffer =>
      integer().check(const CustomExpression<bool>('emergency_buffer >= 0'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

enum StoredRecurringType { installment, bill, subscription, gam3eya }

/// Credit cards (schema v6). The limit is never part of the balance, so it
/// isn't stored.
@DataClassName('CreditCardRow')
class CreditCards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  IntColumn get statementDay => integer().check(
    const CustomExpression<bool>('statement_day BETWEEN 1 AND 31'),
  )();
  IntColumn get dueDay => integer().check(
    const CustomExpression<bool>('due_day BETWEEN 1 AND 31'),
  )();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Card debt a cycle starts with: carried over or entered at setup.
@DataClassName('CycleCardDueRow')
class CycleCardDues extends Table {
  IntColumn get cycleId => integer().references(BudgetCycles, #id)();
  IntColumn get cardId => integer().references(CreditCards, #id)();

  /// Negative when the card is in credit (schema v7).
  IntColumn get amount => integer()();

  @override
  Set<Column<Object>> get primaryKey => {cycleId, cardId};
}

/// Monthly commitments (schema v5). Cycles copy their due dates when they
/// are created, so edits only change future cycles.
@DataClassName('RecurringTemplateRow')
class RecurringTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get type => textEnum<StoredRecurringType>()();
  IntColumn get amount =>
      integer().check(const CustomExpression<bool>('amount >= 0'))();
  IntColumn get dueDay => integer().check(
    const CustomExpression<bool>('due_day BETWEEN 1 AND 31'),
  )();

  /// First of the month of the first tracked payment (UTC midnight).
  DateTimeColumn get firstDueMonth => dateTime()();

  /// Due dates before this day are never put in a cycle.
  DateTimeColumn get trackedFrom => dateTime()();
  IntColumn get months => integer().nullable()();
  IntColumn get alreadyPaid => integer().withDefault(const Constant(0))();
  DateTimeColumn get payoutMonth => dateTime().nullable()();
  IntColumn get payoutAmount => integer().nullable()();
  BoolColumn get payoutAlreadyReceived =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get ended => boolean().withDefault(const Constant(false))();

  /// The id from an imported JSON file, so a second import adds nothing.
  TextColumn get externalId => text().nullable().unique()();

  /// An installment bought on this card (v6).
  IntColumn get cardId => integer().nullable().references(CreditCards, #id)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Money expected on a date that isn't tied to a gam3eya template (from an
/// import). Never counted until received.
@DataClassName('StandalonePayoutRow')
class StandalonePayouts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  IntColumn get amount =>
      integer().check(const CustomExpression<bool>('amount >= 0'))();

  /// Date only (UTC midnight).
  DateTimeColumn get date => dateTime()();

  /// Already handled before the import: never expected.
  BoolColumn get handledBefore =>
      boolean().withDefault(const Constant(false))();
  TextColumn get externalId => text().nullable().unique()();

  /// The gam3eya this payout was linked to (v8): it is that gam3eya's
  /// payout, with this amount and date.
  IntColumn get templateId =>
      integer().nullable().references(RecurringTemplates, #id)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Changes to one row of a template's schedule before it is in a cycle
/// (v8). A row is a template's payment for one month, its [slot]; moving it
/// keeps the slot, so installment counts hold.
@DataClassName('ScheduleOverrideRow')
class ScheduleOverrides extends Table {
  IntColumn get templateId => integer().references(RecurringTemplates, #id)();

  /// First of the row's original month (UTC midnight).
  DateTimeColumn get slot => dateTime()();
  IntColumn get amount => integer().nullable().check(
    const CustomExpression<bool>('amount IS NULL OR amount > 0'),
  )();

  /// Date only (UTC midnight).
  DateTimeColumn get dueDate => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {templateId, slot};
}

/// What an expense was for (v9). The four presets are seeded with [preset]
/// set and no [name], so they show in the app's language until renamed.
/// Deleting one archives it: past expenses keep their label.
@DataClassName('ExpenseCategoryRow')
class ExpenseCategories extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// coffee, transport, food or home for the seeded ones.
  TextColumn get preset => text().nullable().unique()();
  TextColumn get name => text().nullable().withLength(min: 1, max: 40)();

  /// Prefilled in quick add when the category is picked.
  IntColumn get usualAmount => integer().nullable().check(
    const CustomExpression<bool>('usual_amount IS NULL OR usual_amount > 0'),
  )();
  IntColumn get position => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

/// A reminder to log one category, at [minuteOfDay] (local time) on the
/// [weekdays] set (bit 0 Monday to bit 6 Sunday) (v9).
@DataClassName('CategoryReminderRow')
class CategoryReminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(ExpenseCategories, #id)();
  IntColumn get minuteOfDay => integer().check(
    const CustomExpression<bool>('minute_of_day BETWEEN 0 AND 1439'),
  )();
  IntColumn get weekdays => integer().check(
    const CustomExpression<bool>('weekdays BETWEEN 1 AND 127'),
  )();
}

/// Commitments of a cycle. Never deleted: removal is a dated event.
@DataClassName('BudgetCommitmentRow')
class BudgetCommitments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cycleId => integer().references(BudgetCycles, #id)();
  TextColumn get title => text().withLength(min: 1, max: 80)();
  IntColumn get amount =>
      integer().check(const CustomExpression<bool>('amount >= 0'))();

  /// True when reserved from the cycle's first day. False when added later
  /// with a [BudgetEventKind.commitmentAdded] event.
  BoolColumn get fromStart => boolean().withDefault(const Constant(true))();

  /// The previous cycle's commitment this one was carried over from.
  IntColumn get carriedFromId =>
      integer().nullable().references(BudgetCommitments, #id)();

  /// Set when the commitment is a due date of a recurring template.
  IntColumn get templateId =>
      integer().nullable().references(RecurringTemplates, #id)();
  DateTimeColumn get dueDate => dateTime().nullable()();

  /// "3 of 12" for installments and gam3eyas.
  IntColumn get sequence => integer().nullable()();
  IntColumn get sequenceTotal => integer().nullable()();

  /// A due date the user removed while setting up the cycle. Never part of
  /// the budget; kept so the month isn't offered again.
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();

  /// A month of a card installment (v6): becomes card due on [dueDate].
  IntColumn get cardId => integer().nullable().references(CreditCards, #id)();

  /// The template row this is (v8): first of its original month.
  DateTimeColumn get slot => dateTime().nullable()();

  /// Removed because its row moved out of the cycle (v8): the row lives
  /// on at its new date, unlike a removed or skipped month.
  BoolColumn get moved => boolean().withDefault(const Constant(false))();
}

enum BudgetEventKind {
  expense,
  commitmentPaid,
  commitmentAdded,
  commitmentRemoved,
  extraIncome,
  balanceCorrection,
  salaryDateChanged,
  cardPurchase,
  cardPayment,
}

enum StoredIncomeMode { addToPot, spreadOverDays, addToBuffer }

/// Everything that happens during a cycle, ordered by [at] then [id].
@TableIndex(name: 'budget_events_by_cycle', columns: {#cycleId, #at})
@DataClassName('BudgetEventRow')
class BudgetEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cycleId => integer().references(BudgetCycles, #id)();
  TextColumn get kind => textEnum<BudgetEventKind>()();
  DateTimeColumn get at => dateTime()();

  /// Expense amount, paid amount, income amount, or the actual balance for a
  /// correction. Null for the other kinds.
  IntColumn get amount => integer().nullable()();
  IntColumn get commitmentId =>
      integer().nullable().references(BudgetCommitments, #id)();
  TextColumn get incomeMode => textEnum<StoredIncomeMode>().nullable()();
  DateTimeColumn get newSalaryDate => dateTime().nullable()();
  TextColumn get note => text().nullable()();

  /// Income only: the gam3eya whose payout this is.
  IntColumn get templateId =>
      integer().nullable().references(RecurringTemplates, #id)();

  /// Income only: the standalone payout this is.
  IntColumn get payoutId =>
      integer().nullable().references(StandalonePayouts, #id)();

  /// Card purchases and payments (v6).
  IntColumn get cardId => integer().nullable().references(CreditCards, #id)();

  /// Expenses and card purchases: what it was for (v9).
  IntColumn get categoryId =>
      integer().nullable().references(ExpenseCategories, #id)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [
    AppSettings,
    BudgetCycles,
    RecurringTemplates,
    StandalonePayouts,
    ScheduleOverrides,
    CreditCards,
    ExpenseCategories,
    CategoryReminders,
    CycleCardDues,
    BudgetCommitments,
    BudgetEvents,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'hesba'));

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedCategories();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(appSettings);
      if (from < 3) {
        // Created with today's columns, so later additions are already there.
        await m.createTable(budgetCycles);
        await m.createTable(recurringTemplates);
        await m.createTable(standalonePayouts);
        await m.createTable(creditCards);
        await m.createTable(cycleCardDues);
        await m.createTable(budgetCommitments);
        await m.createTable(budgetEvents);
        await m.createIndex(budgetEventsByCycle);
      }
      if (from < 4) {
        // The first version's tables. Their data was test data only, so it
        // is dropped, not imported.
        await m.deleteTable('expenses');
        await m.deleteTable('commitments');
        await m.deleteTable('cycles');
      }
      if (from >= 3 && from < 5) {
        await m.createTable(recurringTemplates);
        await m.createTable(standalonePayouts);
        await m.addColumn(budgetCommitments, budgetCommitments.templateId);
        await m.addColumn(budgetCommitments, budgetCommitments.dueDate);
        await m.addColumn(budgetCommitments, budgetCommitments.sequence);
        await m.addColumn(budgetCommitments, budgetCommitments.sequenceTotal);
        await m.addColumn(budgetCommitments, budgetCommitments.skipped);
        await m.addColumn(budgetEvents, budgetEvents.templateId);
        await m.addColumn(budgetEvents, budgetEvents.payoutId);
      }
      if (from >= 3 && from < 6) {
        await m.createTable(creditCards);
        await m.createTable(cycleCardDues);
        // Templates created by the v5 step above already have it.
        if (from == 5) {
          await m.addColumn(recurringTemplates, recurringTemplates.cardId);
        }
        await m.addColumn(budgetCommitments, budgetCommitments.cardId);
        await m.addColumn(budgetEvents, budgetEvents.cardId);
      }
      if (from >= 6 && from < 7) {
        // Drops the amount >= 0 check: a card in credit carries over.
        await m.alterTable(TableMigration(cycleCardDues));
      }
      if (from < 8) await m.createTable(scheduleOverrides);
      if (from >= 3 && from < 8) {
        await m.addColumn(budgetCommitments, budgetCommitments.slot);
        await m.addColumn(budgetCommitments, budgetCommitments.moved);
        // Until now a row never moved: its slot is its due date's month.
        await customStatement(
          "UPDATE budget_commitments SET slot = CAST(strftime('%s', "
          "date(due_date, 'unixepoch', 'start of month')) AS INTEGER) "
          'WHERE template_id IS NOT NULL AND due_date IS NOT NULL',
        );
      }
      if (from >= 5 && from < 8) {
        await m.addColumn(standalonePayouts, standalonePayouts.templateId);
      }
      if (from < 9) {
        await m.createTable(expenseCategories);
        await m.createTable(categoryReminders);
        await _seedCategories();
      }
      if (from >= 3 && from < 9) {
        await m.addColumn(budgetEvents, budgetEvents.categoryId);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// The starting categories, in this order.
  static const presetCategories = ['coffee', 'transport', 'food', 'home'];

  Future<void> _seedCategories() async {
    for (final (i, preset) in presetCategories.indexed) {
      await into(expenseCategories).insert(
        ExpenseCategoriesCompanion.insert(
          preset: Value(preset),
          position: Value(i),
        ),
      );
    }
  }
}
