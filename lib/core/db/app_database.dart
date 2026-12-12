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
}

enum BudgetEventKind {
  expense,
  commitmentPaid,
  commitmentAdded,
  commitmentRemoved,
  extraIncome,
  balanceCorrection,
  salaryDateChanged,
}

enum StoredIncomeMode { addToPot, spreadOverDays }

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
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [AppSettings, BudgetCycles, BudgetCommitments, BudgetEvents],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'hesba'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(appSettings);
      if (from < 3) {
        await m.createTable(budgetCycles);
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
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
