import 'package:drift/drift.dart';

import '../../../core/date_only.dart';
import '../../../core/db/app_database.dart';

/// One-off copy of the first version's data (tables `cycles`, `commitments`,
/// `expenses`) into the budget tables. Run once at the phase 3 switchover,
/// not in a schema migration, because the old screens keep writing to the
/// old tables until then.
///
/// How the old version stored money: `startingBalancePiasters` is what the
/// user had on `balanceRecordedOn`. Expenses on or after that day were
/// deducted from it; earlier expenses were already reflected in it. Paid
/// commitments were not deducted (the balance was entered after paying
/// them); unpaid ones were reserved.
///
/// So the import starts the new cycle on `balanceRecordedOn` with that
/// balance, reserves only the unpaid commitments, and copies only expenses
/// from that day on. Nothing is deducted twice.
class LegacyBudgetImporter {
  LegacyBudgetImporter(this._db);

  final AppDatabase _db;

  /// Imports the newest old cycle and its expenses. Does nothing, and
  /// returns null, when there is no old cycle or the budget tables already
  /// hold a cycle. Returns the new cycle's id otherwise.
  Future<int?> importOnce() => _db.transaction(() async {
    final existing = await (_db.select(
      _db.budgetCycles,
    )..limit(1)).getSingleOrNull();
    if (existing != null) return null;

    final old =
        await (_db.select(_db.cycles)
              ..orderBy([(t) => OrderingTerm.desc(t.id)])
              ..limit(1))
            .getSingleOrNull();
    if (old == null) return null;

    final start = dateOnly(old.balanceRecordedOn.toUtc());
    var salary = dateOnly(old.nextSalaryDate.toUtc());
    if (!salary.isAfter(start)) salary = start.add(const Duration(days: 1));

    final cycleId = await _db
        .into(_db.budgetCycles)
        .insert(
          BudgetCyclesCompanion.insert(
            startDate: start,
            salaryDate: salary,
            openingBalance: old.startingBalancePiasters,
            emergencyBuffer: old.emergencyBufferPiasters < 0
                ? 0
                : old.emergencyBufferPiasters,
          ),
        );

    final commitments =
        await (_db.select(_db.commitments)
              ..where((t) => t.cycleId.equals(old.id) & t.isPaid.equals(false))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    for (final c in commitments) {
      await _db
          .into(_db.budgetCommitments)
          .insert(
            BudgetCommitmentsCompanion.insert(
              cycleId: cycleId,
              title: c.title,
              amount: c.amountPiasters,
            ),
          );
    }

    // Old expenses are compared by local calendar day.
    final firstLocalDay = DateTime(start.year, start.month, start.day);
    final expenses =
        await (_db.select(_db.expenses)
              ..where((t) => t.spentAt.isBiggerOrEqualValue(firstLocalDay))
              ..orderBy([
                (t) => OrderingTerm.asc(t.spentAt),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    for (final e in expenses) {
      await _db
          .into(_db.budgetEvents)
          .insert(
            BudgetEventsCompanion.insert(
              cycleId: cycleId,
              kind: BudgetEventKind.expense,
              at: e.spentAt,
              amount: Value(e.amountPiasters),
              note: Value(e.note),
            ),
          );
    }
    return cycleId;
  });
}
