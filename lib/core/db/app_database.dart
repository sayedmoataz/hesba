import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// One row per salary cycle. The newest row is the active cycle.
@DataClassName('CycleRow')
class Cycles extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get startingBalancePiasters => integer()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get balanceRecordedOn => dateTime()();
  DateTimeColumn get nextSalaryDate => dateTime()();
  IntColumn get emergencyBufferPiasters => integer()();
  IntColumn get savingsPotPiasters =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('CommitmentRow')
class Commitments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cycleId =>
      integer().references(Cycles, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 80)();
  IntColumn get amountPiasters => integer()();
  BoolColumn get isPaid => boolean().withDefault(const Constant(false))();
}

/// Logged expenses. Not tied to a cycle row: the allowance picks the ones
/// spent on or after the active cycle's start date.
@DataClassName('ExpenseRow')
class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amountPiasters =>
      integer().check(const CustomExpression<bool>('amount_piasters > 0'))();
  DateTimeColumn get spentAt => dateTime()();
  TextColumn get note => text().nullable()();
}

/// Small app preferences (theme, language...) as key/value text.
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [Cycles, Commitments, Expenses, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'hesba'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(appSettings);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
