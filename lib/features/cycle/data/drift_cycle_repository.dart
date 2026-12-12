import 'package:drift/drift.dart';

import '../../../core/date_only.dart';
import '../../../core/db/app_database.dart';
import '../domain/commitment.dart';
import '../domain/cycle.dart';
import '../domain/cycle_repository.dart';

class DriftCycleRepository implements CycleRepository {
  DriftCycleRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Cycle?> getActiveCycle() async {
    final row =
        await (_db.select(_db.cycles)
              ..orderBy([(t) => OrderingTerm.desc(t.id)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    final commitmentRows =
        await (_db.select(_db.commitments)
              ..where((t) => t.cycleId.equals(row.id))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return _toDomain(row, commitmentRows);
  }

  @override
  Stream<Cycle?> watchActiveCycle() => _db
      .customSelect('SELECT 1', readsFrom: {_db.cycles, _db.commitments})
      .watch()
      .asyncMap((_) => getActiveCycle());

  @override
  Future<Cycle> saveCycle(Cycle cycle) async {
    final id = await _db.transaction(() async {
      final companion = CyclesCompanion(
        startingBalancePiasters: Value(cycle.startingBalancePiasters),
        startDate: Value(dateOnly(cycle.startDate)),
        balanceRecordedOn: Value(dateOnly(cycle.balanceRecordedOn)),
        nextSalaryDate: Value(dateOnly(cycle.nextSalaryDate)),
        emergencyBufferPiasters: Value(cycle.emergencyBufferPiasters),
        savingsPotPiasters: Value(cycle.savingsPotPiasters),
      );
      final int cycleId;
      if (cycle.id == null) {
        cycleId = await _db.into(_db.cycles).insert(companion);
      } else {
        cycleId = cycle.id!;
        await (_db.update(
          _db.cycles,
        )..where((t) => t.id.equals(cycleId))).write(companion);
        await (_db.delete(
          _db.commitments,
        )..where((t) => t.cycleId.equals(cycleId))).go();
      }
      for (final c in cycle.commitments) {
        await _db
            .into(_db.commitments)
            .insert(
              CommitmentsCompanion.insert(
                cycleId: cycleId,
                title: c.title.trim(),
                amountPiasters: c.amountPiasters,
                isPaid: Value(c.isPaid),
              ),
            );
      }
      return cycleId;
    });
    return (await getActiveCycle()) ??
        (throw StateError('Cycle $id was not stored'));
  }

  Cycle _toDomain(CycleRow row, List<CommitmentRow> commitments) => Cycle(
    id: row.id,
    startingBalancePiasters: row.startingBalancePiasters,
    startDate: dateOnly(row.startDate),
    balanceRecordedOn: dateOnly(row.balanceRecordedOn),
    nextSalaryDate: dateOnly(row.nextSalaryDate),
    emergencyBufferPiasters: row.emergencyBufferPiasters,
    savingsPotPiasters: row.savingsPotPiasters,
    commitments: [
      for (final c in commitments)
        Commitment(
          id: c.id,
          title: c.title,
          amountPiasters: c.amountPiasters,
          isPaid: c.isPaid,
        ),
    ],
  );
}
