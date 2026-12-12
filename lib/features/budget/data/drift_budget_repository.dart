import 'package:drift/drift.dart';

import '../../../core/date_only.dart';
import '../../../core/db/app_database.dart';
import '../domain/budget_cycle.dart';
import '../domain/budget_event.dart';
import '../domain/budget_repository.dart';
import '../domain/cycle_rollover.dart';
import '../domain/expense_date_rule.dart';

class DriftBudgetRepository implements BudgetRepository {
  DriftBudgetRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  // ---------------------------------------------------------------- reading

  @override
  Future<CycleRecord?> loadActive() async {
    final row = await (_activeCycleQuery()..limit(1)).getSingleOrNull();
    return row == null ? null : _load(row);
  }

  @override
  Stream<CycleRecord?> watchActive() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.budgetCycles, _db.budgetCommitments, _db.budgetEvents},
      )
      .watch()
      .asyncMap((_) => loadActive());

  @override
  Future<List<CycleRecord>> loadAll() async {
    final rows = await _activeCycleQuery().get();
    return [for (final row in rows) await _load(row)];
  }

  SimpleSelectStatement<$BudgetCyclesTable, BudgetCycleRow>
  _activeCycleQuery() => _db.select(_db.budgetCycles)
    ..orderBy([
      (t) => OrderingTerm.desc(t.startDate),
      (t) => OrderingTerm.desc(t.id),
    ]);

  Future<CycleRecord> _load(BudgetCycleRow row) async {
    final commitmentRows =
        await (_db.select(_db.budgetCommitments)
              ..where((t) => t.cycleId.equals(row.id))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    final eventRows =
        await (_db.select(_db.budgetEvents)
              ..where((t) => t.cycleId.equals(row.id))
              ..orderBy([
                (t) => OrderingTerm.asc(t.at),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    final commitmentsById = {for (final c in commitmentRows) c.id: c};
    return CycleRecord(
      id: row.id,
      cycle: BudgetCycle(
        startDate: _day(row.startDate),
        salaryDate: _day(row.salaryDate),
        openingBalance: row.openingBalance,
        emergencyBuffer: row.emergencyBuffer,
        commitments: [
          for (final c in commitmentRows)
            if (c.fromStart) ReservedCommitment(id: c.id, amount: c.amount),
        ],
      ),
      commitments: [
        for (final c in commitmentRows)
          StoredCommitment(
            id: c.id,
            title: c.title,
            amount: c.amount,
            fromStart: c.fromStart,
            carriedFromId: c.carriedFromId,
          ),
      ],
      events: [for (final e in eventRows) _toEvent(e, commitmentsById)],
    );
  }

  /// Date-only values are stored as UTC midnight; read them back in UTC so the
  /// day doesn't shift in time zones behind UTC.
  static DateTime _day(DateTime stored) => dateOnly(stored.toUtc());

  BudgetEvent _toEvent(
    BudgetEventRow e,
    Map<int, BudgetCommitmentRow> commitments,
  ) => switch (e.kind) {
    BudgetEventKind.expense => ExpenseEvent(
      id: e.id,
      at: e.at,
      amount: e.amount!,
      note: e.note,
    ),
    BudgetEventKind.commitmentPaid => CommitmentPaidEvent(
      id: e.id,
      at: e.at,
      commitmentId: e.commitmentId!,
      paidAmount: e.amount!,
    ),
    BudgetEventKind.commitmentAdded => CommitmentAddedEvent(
      id: e.id,
      at: e.at,
      commitment: ReservedCommitment(
        id: e.commitmentId!,
        amount: commitments[e.commitmentId!]!.amount,
      ),
    ),
    BudgetEventKind.commitmentRemoved => CommitmentRemovedEvent(
      id: e.id,
      at: e.at,
      commitmentId: e.commitmentId!,
    ),
    BudgetEventKind.extraIncome => ExtraIncomeEvent(
      id: e.id,
      at: e.at,
      amount: e.amount!,
      mode: switch (e.incomeMode!) {
        StoredIncomeMode.addToPot => IncomeMode.addToPot,
        StoredIncomeMode.spreadOverDays => IncomeMode.spreadOverDays,
      },
    ),
    BudgetEventKind.balanceCorrection => BalanceCorrectionEvent(
      id: e.id,
      at: e.at,
      actualBalance: e.amount!,
    ),
    BudgetEventKind.salaryDateChanged => SalaryDateChangedEvent(
      id: e.id,
      at: e.at,
      newSalaryDate: _day(e.newSalaryDate!),
    ),
  };

  // ----------------------------------------------------------------- cycles

  @override
  Future<int> createCycle({
    required DateTime startDate,
    required DateTime salaryDate,
    required int openingBalance,
    required int emergencyBuffer,
    List<NewCommitment> commitments = const [],
  }) {
    // Validates dates and amounts before anything is written.
    BudgetCycle(
      startDate: startDate,
      salaryDate: salaryDate,
      openingBalance: openingBalance,
      emergencyBuffer: emergencyBuffer,
    );
    _checkAmounts(commitments.map((c) => c.amount));
    return _db.transaction(() async {
      final active = await loadActive();
      if (active != null) _checkNoOverlap(active, startDate);
      final id = await _insertCycle(
        startDate,
        salaryDate,
        openingBalance,
        emergencyBuffer,
      );
      for (final c in commitments) {
        await _insertCommitment(id, c.title, c.amount, fromStart: true);
      }
      return id;
    });
  }

  @override
  Future<void> fixCycleSetup({int? openingBalance, int? emergencyBuffer}) =>
      _db.transaction(() async {
        if (emergencyBuffer != null) _checkAmounts([emergencyBuffer]);
        final active = await _requireActive();
        await (_db.update(
          _db.budgetCycles,
        )..where((t) => t.id.equals(active.id))).write(
          BudgetCyclesCompanion(
            openingBalance: Value.absentIfNull(openingBalance),
            emergencyBuffer: Value.absentIfNull(emergencyBuffer),
          ),
        );
      });

  @override
  Future<int> startNextCycle({
    required CycleRollover rollover,
    DateTime? startDate,
    required DateTime salaryDate,
    required int openingBalance,
    required int emergencyBuffer,
    List<NewCommitment> newCommitments = const [],
  }) {
    final start = startDate ?? rollover.startDate;
    rollover.nextCycle(
      startDate: start,
      salaryDate: salaryDate,
      openingBalance: openingBalance,
      emergencyBuffer: emergencyBuffer,
    ); // validates
    _checkAmounts(newCommitments.map((c) => c.amount));
    return _db.transaction(() async {
      final previous = await _requireActive();
      if (!previous.replay(_clock()).isFinished) {
        throw const BudgetStorageException(BudgetStorageError.cycleNotFinished);
      }
      _checkNoOverlap(previous, start);
      final titles = {for (final c in previous.commitments) c.id: c.title};
      final id = await _insertCycle(
        start,
        salaryDate,
        openingBalance,
        emergencyBuffer,
      );
      for (final c in rollover.carriedCommitments) {
        final title = titles[c.id];
        if (title == null) {
          throw const BudgetStorageException(BudgetStorageError.notFound);
        }
        await _insertCommitment(
          id,
          title,
          c.amount,
          fromStart: true,
          carriedFromId: c.id,
        );
      }
      for (final c in newCommitments) {
        await _insertCommitment(id, c.title, c.amount, fromStart: true);
      }
      return id;
    });
  }

  void _checkNoOverlap(CycleRecord previous, DateTime start) {
    final salaryDate = previous.replay(_clock()).salaryDate;
    if (dateOnly(start).isBefore(salaryDate)) {
      throw const BudgetStorageException(
        BudgetStorageError.overlapsPreviousCycle,
      );
    }
  }

  Future<int> _insertCycle(
    DateTime start,
    DateTime salary,
    int openingBalance,
    int buffer,
  ) => _db
      .into(_db.budgetCycles)
      .insert(
        BudgetCyclesCompanion.insert(
          startDate: dateOnly(start),
          salaryDate: dateOnly(salary),
          openingBalance: openingBalance,
          emergencyBuffer: buffer,
        ),
      );

  Future<int> _insertCommitment(
    int cycleId,
    String title,
    int amount, {
    required bool fromStart,
    int? carriedFromId,
  }) => _db
      .into(_db.budgetCommitments)
      .insert(
        BudgetCommitmentsCompanion.insert(
          cycleId: cycleId,
          title: title.trim(),
          amount: amount,
          fromStart: Value(fromStart),
          carriedFromId: Value(carriedFromId),
        ),
      );

  // --------------------------------------------------------------- expenses

  @override
  Future<int> addExpense({
    required int amount,
    required DateTime at,
    String? note,
  }) => _db.transaction(() async {
    _checkAmounts([amount]);
    final active = await _requireActive();
    _checkExpenseDate(active, at);
    return _insertEvent(
      active.id,
      BudgetEventKind.expense,
      at,
      amount: amount,
      note: _cleanNote(note),
    );
  });

  @override
  Future<void> updateExpense(
    int id, {
    required int amount,
    required DateTime at,
    String? note,
  }) => _db.transaction(() async {
    _checkAmounts([amount]);
    final active = await _requireActive();
    await _requireExpenseIn(active, id);
    _checkExpenseDate(active, at);
    await (_db.update(_db.budgetEvents)..where((t) => t.id.equals(id))).write(
      BudgetEventsCompanion(
        amount: Value(amount),
        at: Value(at),
        note: Value(_cleanNote(note)),
      ),
    );
  });

  @override
  Future<void> deleteEntry(int id) => _db.transaction(() async {
    final active = await _requireActive();
    final row = await (_db.select(
      _db.budgetEvents,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw const BudgetStorageException(BudgetStorageError.notFound);
    }
    if (row.cycleId != active.id) {
      throw const BudgetStorageException(BudgetStorageError.readOnlyCycle);
    }
    const deletable = {
      BudgetEventKind.expense,
      BudgetEventKind.commitmentPaid,
      BudgetEventKind.extraIncome,
      BudgetEventKind.balanceCorrection,
    };
    if (!deletable.contains(row.kind)) {
      throw const BudgetStorageException(BudgetStorageError.notDeletable);
    }
    await (_db.delete(_db.budgetEvents)..where((t) => t.id.equals(id))).go();
  });

  @override
  Future<void> deleteExpense(int id) => _db.transaction(() async {
    final active = await _requireActive();
    await _requireExpenseIn(active, id);
    await (_db.delete(_db.budgetEvents)..where((t) => t.id.equals(id))).go();
  });

  void _checkExpenseDate(
    CycleRecord active,
    DateTime at, {
    DateTime? notBefore,
  }) {
    final now = _clock();
    final error = checkExpenseDate(
      cycle: active.cycle,
      salaryDate: active.replay(now).salaryDate,
      at: at,
      now: now,
      notBefore: notBefore,
    );
    if (error != null) throw ExpenseDateException(error);
  }

  Future<void> _requireExpenseIn(CycleRecord active, int id) async {
    final row = await (_db.select(
      _db.budgetEvents,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null || row.kind != BudgetEventKind.expense) {
      throw const BudgetStorageException(BudgetStorageError.notFound);
    }
    if (row.cycleId != active.id) {
      throw const BudgetStorageException(BudgetStorageError.readOnlyCycle);
    }
  }

  static String? _cleanNote(String? note) {
    final trimmed = note?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  // ------------------------------------------------------------ commitments

  @override
  Future<int> payCommitment(
    int commitmentId, {
    required int paidAmount,
    required DateTime at,
  }) => _db.transaction(() async {
    _checkPositive(paidAmount);
    final active = await _requireActive();
    _requireOpenCommitment(active, commitmentId);
    final added = active.events
        .whereType<CommitmentAddedEvent>()
        .where((e) => e.commitment.id == commitmentId)
        .firstOrNull;
    _checkExpenseDate(active, at, notBefore: added?.at);
    // On the day the bill was added, the payment must come after it.
    final paidAt = added != null && !at.isAfter(added.at)
        ? added.at.add(const Duration(seconds: 1))
        : at;
    return _insertEvent(
      active.id,
      BudgetEventKind.commitmentPaid,
      paidAt,
      amount: paidAmount,
      commitmentId: commitmentId,
    );
  });

  @override
  Future<int> addCommitment({
    required String title,
    required int amount,
    required DateTime at,
  }) => _db.transaction(() async {
    _checkAmounts([amount]);
    final active = await _requireActive();
    final id = await _insertCommitment(
      active.id,
      title,
      amount,
      fromStart: false,
    );
    await _insertEvent(
      active.id,
      BudgetEventKind.commitmentAdded,
      at,
      commitmentId: id,
    );
    return id;
  });

  @override
  Future<int> removeCommitment(int commitmentId, {required DateTime at}) =>
      _db.transaction(() async {
        final active = await _requireActive();
        _requireOpenCommitment(active, commitmentId);
        return _insertEvent(
          active.id,
          BudgetEventKind.commitmentRemoved,
          at,
          commitmentId: commitmentId,
        );
      });

  void _requireOpenCommitment(CycleRecord active, int id) {
    if (!active.commitments.any((c) => c.id == id)) {
      throw const BudgetStorageException(BudgetStorageError.notFound);
    }
    final closed = active.events.any(
      (e) => switch (e) {
        CommitmentPaidEvent(:final commitmentId) ||
        CommitmentRemovedEvent(:final commitmentId) => commitmentId == id,
        _ => false,
      },
    );
    if (closed) {
      throw const BudgetStorageException(BudgetStorageError.commitmentClosed);
    }
  }

  // ------------------------------------------------------------ other events

  @override
  Future<int> addIncome({
    required int amount,
    required IncomeMode mode,
    required DateTime at,
  }) => _db.transaction(() async {
    _checkPositive(amount);
    final active = await _requireActive();
    _checkExpenseDate(active, at);
    return _insertEvent(
      active.id,
      BudgetEventKind.extraIncome,
      at,
      amount: amount,
      incomeMode: switch (mode) {
        IncomeMode.addToPot => StoredIncomeMode.addToPot,
        IncomeMode.spreadOverDays => StoredIncomeMode.spreadOverDays,
      },
    );
  });

  @override
  Future<int> correctBalance({
    required int actualBalance,
    required DateTime at,
  }) => _db.transaction(() async {
    final active = await _requireActive();
    return _insertEvent(
      active.id,
      BudgetEventKind.balanceCorrection,
      at,
      amount: actualBalance,
    );
  });

  @override
  Future<int> changeSalaryDate({
    required DateTime newSalaryDate,
    required DateTime at,
  }) => _db.transaction(() async {
    final active = await _requireActive();
    return _insertEvent(
      active.id,
      BudgetEventKind.salaryDateChanged,
      at,
      newSalaryDate: dateOnly(newSalaryDate),
    );
  });

  // ---------------------------------------------------------------- helpers

  Future<CycleRecord> _requireActive() async =>
      await loadActive() ??
      (throw const BudgetStorageException(BudgetStorageError.noActiveCycle));

  Future<int> _insertEvent(
    int cycleId,
    BudgetEventKind kind,
    DateTime at, {
    int? amount,
    int? commitmentId,
    StoredIncomeMode? incomeMode,
    DateTime? newSalaryDate,
    String? note,
  }) => _db
      .into(_db.budgetEvents)
      .insert(
        BudgetEventsCompanion.insert(
          cycleId: cycleId,
          kind: kind,
          at: at,
          amount: Value(amount),
          commitmentId: Value(commitmentId),
          incomeMode: Value(incomeMode),
          newSalaryDate: Value(newSalaryDate),
          note: Value(note),
        ),
      );

  static void _checkPositive(int amount) {
    if (amount <= 0) {
      throw const BudgetStorageException(BudgetStorageError.zeroAmount);
    }
  }

  static void _checkAmounts(Iterable<int> amounts) {
    if (amounts.any((a) => a < 0)) {
      throw const BudgetStorageException(BudgetStorageError.negativeAmount);
    }
  }
}
