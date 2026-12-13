import 'package:drift/drift.dart';

import '../../../core/date_only.dart';
import '../../../core/db/app_database.dart';
import '../domain/budget_calculator.dart';
import '../domain/budget_cycle.dart';
import '../domain/budget_event.dart';
import '../domain/budget_repository.dart';
import '../domain/category.dart';
import '../domain/cycle_rollover.dart';
import '../domain/expense_date_rule.dart';
import '../domain/json_import.dart';
import '../domain/recurring.dart';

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
        readsFrom: {
          _db.budgetCycles,
          _db.budgetCommitments,
          _db.budgetEvents,
          _db.recurringTemplates,
          _db.standalonePayouts,
          _db.scheduleOverrides,
          _db.creditCards,
          _db.cycleCardDues,
        },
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
    final dueRows = await (_db.select(
      _db.cycleCardDues,
    )..where((t) => t.cycleId.equals(row.id))).get();
    return CycleRecord(
      id: row.id,
      cycle: BudgetCycle(
        startDate: _day(row.startDate),
        salaryDate: _day(row.salaryDate),
        openingBalance: row.openingBalance,
        emergencyBuffer: row.emergencyBuffer,
        commitments: [
          for (final c in commitmentRows)
            if (c.fromStart && !c.skipped) _reserved(c),
        ],
        cardDues: {for (final d in dueRows) d.cardId: d.amount},
      ),
      commitments: [
        for (final c in commitmentRows)
          StoredCommitment(
            id: c.id,
            title: c.title,
            amount: c.amount,
            fromStart: c.fromStart,
            carriedFromId: c.carriedFromId,
            templateId: c.templateId,
            dueDate: c.dueDate == null ? null : _day(c.dueDate!),
            sequence: c.sequence,
            sequenceTotal: c.sequenceTotal,
            skipped: c.skipped,
            cardId: c.cardId,
            slot: c.slot == null ? null : _day(c.slot!),
          ),
      ],
      events: [for (final e in eventRows) _toEvent(e, commitmentsById)],
    );
  }

  /// Date-only values are stored as UTC midnight; read them back in UTC so the
  /// day doesn't shift in time zones behind UTC.
  static DateTime _day(DateTime stored) => dateOnly(stored.toUtc());

  static ReservedCommitment _reserved(BudgetCommitmentRow c) =>
      ReservedCommitment(
        id: c.id,
        amount: c.amount,
        cardId: c.cardId,
        dueDate: c.cardId == null || c.dueDate == null
            ? null
            : _day(c.dueDate!),
      );

  BudgetEvent _toEvent(
    BudgetEventRow e,
    Map<int, BudgetCommitmentRow> commitments,
  ) => switch (e.kind) {
    BudgetEventKind.expense => ExpenseEvent(
      id: e.id,
      at: e.at,
      amount: e.amount!,
      note: e.note,
      categoryId: e.categoryId,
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
      commitment: _reserved(commitments[e.commitmentId!]!),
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
      mode: IncomeMode.values.byName(e.incomeMode!.name),
      templateId: e.templateId,
      payoutId: e.payoutId,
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
    BudgetEventKind.cardPurchase => CardPurchaseEvent(
      id: e.id,
      at: e.at,
      cardId: e.cardId!,
      amount: e.amount!,
      note: e.note,
      categoryId: e.categoryId,
    ),
    BudgetEventKind.cardPayment => CardPaymentEvent(
      id: e.id,
      at: e.at,
      cardId: e.cardId!,
      amount: e.amount!,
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
    List<NewCommitment> skipped = const [],
    Map<int, int> cardDues = const {},
  }) {
    // Validates dates and amounts before anything is written.
    BudgetCycle(
      startDate: startDate,
      salaryDate: salaryDate,
      openingBalance: openingBalance,
      emergencyBuffer: emergencyBuffer,
      cardDues: cardDues,
    );
    _checkAmounts(commitments.map((c) => c.amount));
    // Debt typed at setup; only a carried-over card can be in credit.
    _checkAmounts(cardDues.values);
    return _db.transaction(() async {
      final active = await loadActive();
      if (active != null) _checkNoOverlap(active, startDate);
      await _checkCardMonths(
        from: startDate,
        before: salaryDate,
        commitments: commitments,
        skipped: skipped,
        openCommitmentIds: const {},
      );
      final id = await _insertCycle(
        startDate,
        salaryDate,
        openingBalance,
        emergencyBuffer,
      );
      for (final c in commitments) {
        await _insertNew(id, c);
      }
      for (final c in skipped) {
        await _insertNew(id, c, skipped: true);
      }
      await _insertCardDues(id, cardDues);
      return id;
    });
  }

  Future<void> _insertCardDues(int cycleId, Map<int, int> dues) async {
    for (final MapEntry(key: cardId, value: amount) in dues.entries) {
      if (amount == 0) continue;
      await _db
          .into(_db.cycleCardDues)
          .insert(
            CycleCardDuesCompanion.insert(
              cycleId: cycleId,
              cardId: cardId,
              amount: amount,
            ),
          );
    }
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
    List<NewCommitment> skipped = const [],
    Map<int, int>? cardDues,
  }) {
    final start = startDate ?? rollover.startDate;
    final dues = cardDues ?? rollover.carriedCardDues;
    rollover.nextCycle(
      startDate: start,
      salaryDate: salaryDate,
      openingBalance: openingBalance,
      emergencyBuffer: emergencyBuffer,
      cardDues: dues,
    ); // validates
    _checkAmounts(newCommitments.map((c) => c.amount));
    // A card can only be in credit by carrying it over unchanged.
    for (final MapEntry(key: card, value: due) in dues.entries) {
      if (due < 0 && rollover.carriedCardDues[card] != due) {
        throw const BudgetStorageException(BudgetStorageError.negativeAmount);
      }
    }
    return _db.transaction(() async {
      final previous = await _requireActive();
      final finished = previous.replay(_clock());
      if (!finished.isFinished) {
        throw const BudgetStorageException(BudgetStorageError.cycleNotFinished);
      }
      _checkNoOverlap(previous, start);
      // Card months still waiting for their statement day can't be dropped.
      final carriedIds = {for (final c in rollover.carriedCommitments) c.id};
      final carried = {for (final c in rollover.carriedCommitments) c.id: c};
      for (final c in finished.unpaidCommitments) {
        if (c.cardId != null && carried[c.id]?.amount != c.amount) {
          throw const BudgetStorageException(
            BudgetStorageError.paidThroughCard,
          );
        }
      }
      final first =
          await (_db.select(_db.budgetCycles)
                ..orderBy([(t) => OrderingTerm.asc(t.startDate)])
                ..limit(1))
              .getSingle();
      await _checkCardMonths(
        from: _day(first.startDate),
        before: salaryDate,
        commitments: newCommitments,
        skipped: skipped,
        openCommitmentIds: carriedIds,
      );
      final old = {for (final c in previous.commitments) c.id: c};
      final id = await _insertCycle(
        start,
        salaryDate,
        openingBalance,
        emergencyBuffer,
      );
      for (final c in rollover.carriedCommitments) {
        final from = old[c.id];
        if (from == null) {
          throw const BudgetStorageException(BudgetStorageError.notFound);
        }
        await _insertCommitment(
          id,
          from.title,
          c.amount,
          fromStart: true,
          carriedFromId: c.id,
          templateId: from.templateId,
          dueDate: from.dueDate,
          sequence: from.sequence,
          sequenceTotal: from.sequenceTotal,
          cardId: from.cardId,
          slot: from.slot,
        );
      }
      for (final c in newCommitments) {
        await _insertNew(id, c);
      }
      for (final c in skipped) {
        await _insertNew(id, c, skipped: true);
      }
      await _insertCardDues(id, dues);
      return id;
    });
  }

  /// A new cycle must take every card installment month due in it, at the
  /// template's amount: the bank charges them whatever the cycle says.
  Future<void> _checkCardMonths({
    required DateTime from,
    required DateTime before,
    required List<NewCommitment> commitments,
    required List<NewCommitment> skipped,
    required Set<int> openCommitmentIds,
  }) async {
    if (skipped.any((c) => c.cardId != null)) {
      throw const BudgetStorageException(BudgetStorageError.paidThroughCard);
    }
    final snapshot = await loadRecurring();
    for (final c in commitments.where((c) => c.cardId != null)) {
      final template = c.templateId == null
          ? null
          : snapshot.template(c.templateId!);
      if (template == null || template.amount != c.amount) {
        throw const BudgetStorageException(BudgetStorageError.paidThroughCard);
      }
    }
    final expected = RecurringPlanner.due(
      snapshot,
      from: from,
      before: before,
      openCommitmentIds: openCommitmentIds,
    ).where((d) => d.cardId != null);
    for (final d in expected) {
      final present = commitments.any(
        (c) =>
            c.templateId == d.templateId &&
            c.dueDate != null &&
            dateOnly(c.dueDate!) == d.dueDate,
      );
      if (!present) {
        throw const BudgetStorageException(BudgetStorageError.paidThroughCard);
      }
    }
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

  Future<int> _insertNew(
    int cycleId,
    NewCommitment c, {
    bool skipped = false,
  }) => _insertCommitment(
    cycleId,
    c.title,
    c.amount,
    fromStart: !skipped,
    skipped: skipped,
    templateId: c.templateId,
    dueDate: c.dueDate,
    sequence: c.sequence,
    sequenceTotal: c.sequenceTotal,
    cardId: c.cardId,
    slot: c.slot,
  );

  Future<int> _insertCommitment(
    int cycleId,
    String title,
    int amount, {
    required bool fromStart,
    int? carriedFromId,
    int? templateId,
    DateTime? dueDate,
    int? sequence,
    int? sequenceTotal,
    bool skipped = false,
    int? cardId,
    DateTime? slot,
  }) => _db
      .into(_db.budgetCommitments)
      .insert(
        BudgetCommitmentsCompanion.insert(
          cycleId: cycleId,
          title: title.trim(),
          amount: amount,
          fromStart: Value(fromStart),
          carriedFromId: Value(carriedFromId),
          templateId: Value(templateId),
          dueDate: Value(dueDate == null ? null : dateOnly(dueDate)),
          sequence: Value(sequence),
          sequenceTotal: Value(sequenceTotal),
          skipped: Value(skipped),
          cardId: Value(cardId),
          slot: Value(
            slot ??
                (templateId != null && dueDate != null
                    ? TemplateOccurrence.slotOf(dueDate)
                    : null),
          ),
        ),
      );

  // --------------------------------------------------------------- expenses

  @override
  Future<int> addExpense({
    required int amount,
    required DateTime at,
    String? note,
    int? categoryId,
  }) => _db.transaction(() async {
    _checkAmounts([amount]);
    final active = await _requireActive();
    _checkExpenseDate(active, at);
    await _requireCategory(categoryId);
    return _insertEvent(
      active.id,
      BudgetEventKind.expense,
      at,
      amount: amount,
      note: _cleanNote(note),
      categoryId: categoryId,
    );
  });

  @override
  Future<void> updateExpense(
    int id, {
    required int amount,
    required DateTime at,
    String? note,
    int? categoryId,
  }) => _db.transaction(() async {
    _checkAmounts([amount]);
    final active = await _requireActive();
    final old = await _requireExpenseIn(active, id);
    _checkExpenseDate(active, at);
    // An archived category stays on an expense that already had it.
    if (categoryId != old.categoryId) await _requireCategory(categoryId);
    await (_db.update(_db.budgetEvents)..where((t) => t.id.equals(id))).write(
      BudgetEventsCompanion(
        amount: Value(amount),
        at: Value(at),
        note: Value(_cleanNote(note)),
        categoryId: Value(categoryId),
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
      BudgetEventKind.cardPurchase,
      BudgetEventKind.cardPayment,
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

  Future<BudgetEventRow> _requireExpenseIn(CycleRecord active, int id) async {
    final row = await (_db.select(
      _db.budgetEvents,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null || row.kind != BudgetEventKind.expense) {
      throw const BudgetStorageException(BudgetStorageError.notFound);
    }
    if (row.cycleId != active.id) {
      throw const BudgetStorageException(BudgetStorageError.readOnlyCycle);
    }
    return row;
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
    return _addLater(
      active.id,
      NewCommitment(title: title, amount: amount),
      at,
    );
  });

  /// A commitment added after the cycle started, reserved on [at].
  Future<int> _addLater(
    int cycleId,
    NewCommitment c,
    DateTime at, {
    String? note,
  }) async {
    final id = await _insertCommitment(
      cycleId,
      c.title,
      c.amount,
      fromStart: false,
      templateId: c.templateId,
      dueDate: c.dueDate,
      sequence: c.sequence,
      sequenceTotal: c.sequenceTotal,
      cardId: c.cardId,
      slot: c.slot,
    );
    await _insertEvent(
      cycleId,
      BudgetEventKind.commitmentAdded,
      at,
      commitmentId: id,
      note: note,
    );
    return id;
  }

  /// Marks the "added" event of a row that marking paid pulled into the
  /// cycle, so undoing the payment takes it out again.
  static const _paidEarlyNote = 'paidEarly';

  @override
  Future<int> removeCommitment(int commitmentId, {required DateTime at}) =>
      _db.transaction(() async {
        final active = await _requireActive();
        _requireOpenCommitment(active, commitmentId);
        final commitment = active.commitments.firstWhere(
          (c) => c.id == commitmentId,
        );
        if (commitment.cardId != null) {
          throw const BudgetStorageException(
            BudgetStorageError.paidThroughCard,
          );
        }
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
      incomeMode: StoredIncomeMode.values.byName(mode.name),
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

  // -------------------------------------------------------------- recurring

  @override
  Future<RecurringSnapshot> loadRecurring() async {
    final templates = await (_db.select(
      _db.recurringTemplates,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    final rows = await (_db.select(
      _db.budgetCommitments,
    )..where((t) => t.templateId.isNotNull())).get();
    final paidAmounts = {
      for (final e
          in await (_db.select(_db.budgetEvents)..where(
                (t) => t.kind.equalsValue(BudgetEventKind.commitmentPaid),
              ))
              .get())
        e.commitmentId: e.amount,
    };
    final paidIds = paidAmounts.keys.toSet();
    // A carried-over copy stands for the row from then on.
    final carriedForward = {
      for (final r in rows)
        if (r.carriedFromId != null) r.carriedFromId!,
    };
    final activeId =
        (await (_activeCycleQuery()..limit(1)).getSingleOrNull())?.id;
    final removedIds = {
      for (final e
          in await (_db.select(_db.budgetEvents)..where(
                (t) => t.kind.equalsValue(BudgetEventKind.commitmentRemoved),
              ))
              .get())
        e.commitmentId,
    };
    final today = dateOnly(_clock());
    // A card installment month counts as paid once it moved to the card's
    // due on its date.
    bool chargedToCard(BudgetCommitmentRow r) =>
        r.cardId != null &&
        !r.skipped &&
        !removedIds.contains(r.id) &&
        !_day(r.dueDate!).isAfter(today);
    final payouts = await (_db.select(
      _db.budgetEvents,
    )..where((t) => t.templateId.isNotNull() | t.payoutId.isNotNull())).get();
    final standalone = await (_db.select(
      _db.standalonePayouts,
    )..orderBy([(t) => OrderingTerm.asc(t.date)])).get();
    final cards = await (_db.select(
      _db.creditCards,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    final first =
        await (_db.select(_db.budgetCycles)
              ..orderBy([(t) => OrderingTerm.asc(t.startDate)])
              ..limit(1))
            .getSingleOrNull();
    return RecurringSnapshot(
      templates: [for (final t in templates) _toTemplate(t)],
      occurrences: [
        for (final r in rows)
          if (r.dueDate != null && !carriedForward.contains(r.id))
            _occurrence(
              r,
              paid: paidIds.contains(r.id) || chargedToCard(r),
              paidAmount: paidAmounts[r.id],
              removed: removedIds.contains(r.id),
              activeId: activeId,
            ),
      ],
      overrides: [
        for (final o in await _db.select(_db.scheduleOverrides).get())
          ScheduleOverride(
            templateId: o.templateId,
            slot: _day(o.slot),
            amount: o.amount,
            dueDate: o.dueDate == null ? null : _day(o.dueDate!),
          ),
      ],
      receivedPayouts: {
        for (final e in payouts)
          if (e.templateId != null) e.templateId!,
      },
      standalonePayouts: [
        for (final p in standalone)
          StandalonePayout(
            id: p.id,
            name: p.name,
            amount: p.amount,
            date: _day(p.date),
            handledBefore: p.handledBefore,
            templateId: p.templateId,
          ),
      ],
      receivedStandalone: {
        for (final e in payouts)
          if (e.payoutId != null) e.payoutId!,
      },
      importedTemplateIds: {
        for (final t in templates)
          if (t.externalId != null) t.externalId!,
      },
      importedPayoutIds: {
        for (final p in standalone)
          if (p.externalId != null) p.externalId!,
      },
      cards: [
        for (final c in cards)
          CreditCard(
            id: c.id,
            name: c.name,
            statementDay: c.statementDay,
            dueDay: c.dueDay,
          ),
      ],
      firstCycleStart: first == null ? null : _day(first.startDate),
    );
  }

  static TemplateOccurrence _occurrence(
    BudgetCommitmentRow r, {
    required bool paid,
    required int? paidAmount,
    required bool removed,
    required int? activeId,
  }) => TemplateOccurrence(
    commitmentId: r.id,
    templateId: r.templateId!,
    dueDate: _day(r.dueDate!),
    slot: r.slot == null ? null : _day(r.slot!),
    paid: paid,
    amount: r.amount,
    moved: r.moved,
    // Skipped, removed, or left unpaid in an old cycle without being
    // carried over: the payment moved on to a later month.
    dropped:
        !paid && !r.moved && (r.skipped || removed || r.cycleId != activeId),
    paidAmount: paid ? paidAmount : null,
    inActiveCycle: r.cycleId == activeId,
  );

  static RecurringTemplate _toTemplate(RecurringTemplateRow t) =>
      RecurringTemplate(
        id: t.id,
        name: t.name,
        type: RecurringType.values.byName(t.type.name),
        amount: t.amount,
        dueDay: t.dueDay,
        firstDueMonth: _day(t.firstDueMonth),
        trackedFrom: _day(t.trackedFrom),
        months: t.months,
        alreadyPaid: t.alreadyPaid,
        payoutMonth: t.payoutMonth == null ? null : _day(t.payoutMonth!),
        payoutAmount: t.payoutAmount,
        payoutAlreadyReceived: t.payoutAlreadyReceived,
        ended: t.ended,
        cardId: t.cardId,
      );

  @override
  Future<int> addTemplate(TemplateInput input, {required DateTime at}) =>
      _db.transaction(() async {
        _checkTemplate(input);
        final firstDue = RecurringTemplate(
          id: 0,
          name: input.name,
          type: input.type,
          amount: input.amount,
          dueDay: input.dueDay,
          firstDueMonth: input.firstDueMonth,
          trackedFrom: input.firstDueMonth,
        ).dueDateIn(input.firstDueMonth);
        final active = await loadActive();
        final replay = active?.replay(_clock());
        // While a cycle runs, earlier due dates are not tracked: the user is
        // adding it today. After the salary date, the next cycle starts at
        // the old salary date.
        final DateTime notBefore;
        if (replay == null) {
          notBefore = firstDue;
        } else if (replay.isFinished) {
          notBefore = replay.salaryDate;
        } else {
          notBefore = dateOnly(at);
        }
        final trackedFrom = firstDue.isAfter(notBefore) ? firstDue : notBefore;
        final id = await _db
            .into(_db.recurringTemplates)
            .insert(
              _templateCompanion(input)
                  .copyWith(trackedFrom: Value(trackedFrom)),
            );
        if (active != null && replay != null && !replay.isFinished) {
          final snapshot = await loadRecurring();
          final due = RecurringPlanner.due(
            snapshot.only(id),
            from: trackedFrom,
            before: replay.salaryDate,
            openCommitmentIds: const {},
          );
          for (final d in due) {
            await _addLater(active.id, NewCommitment.due(d), at);
          }
        }
        return id;
      });

  @override
  Future<void> updateTemplate(int id, TemplateInput input) => _db.transaction(
    () async {
      _checkTemplate(input);
      final row = await _requireTemplate(id);
      if (row.type.name != input.type.name) {
        throw const BudgetStorageException(BudgetStorageError.invalidTemplate);
      }
      await (_db.update(
        _db.recurringTemplates,
      )..where((t) => t.id.equals(id))).write(
        // Which due dates are tracked never changes.
        _templateCompanion(input).copyWith(trackedFrom: const Value.absent()),
      );
    },
  );

  @override
  Future<void> endTemplate(int id) => _db.transaction(() async {
    await _requireTemplate(id);
    await (_db.update(_db.recurringTemplates)..where((t) => t.id.equals(id)))
        .write(const RecurringTemplatesCompanion(ended: Value(true)));
  });

  @override
  Future<int> receivePayout({
    int? templateId,
    int? payoutId,
    required int amount,
    required IncomeMode mode,
    required DateTime at,
  }) => _db.transaction(() async {
    _checkPositive(amount);
    if ((templateId == null) == (payoutId == null)) {
      throw const BudgetStorageException(BudgetStorageError.notFound);
    }
    final snapshot = await loadRecurring();
    final expected = RecurringPlanner.expectedPayouts(
      snapshot,
      before: DateTime.utc(9999),
    );
    final open = expected.any(
      (p) =>
          (templateId != null && p.templateId == templateId) ||
          (payoutId != null && p.payoutId == payoutId),
    );
    if (!open) {
      final known = templateId != null
          ? snapshot.template(templateId)?.payoutDate != null
          : snapshot.standalonePayouts.any((p) => p.id == payoutId);
      throw BudgetStorageException(
        known
            ? BudgetStorageError.payoutReceived
            : BudgetStorageError.invalidTemplate,
      );
    }
    final active = await _requireActive();
    _checkExpenseDate(active, at);
    return _insertEvent(
      active.id,
      BudgetEventKind.extraIncome,
      at,
      amount: amount,
      incomeMode: StoredIncomeMode.values.byName(mode.name),
      templateId: templateId,
      payoutId: payoutId,
    );
  });

  // --------------------------------------------------------------- schedule

  /// The running cycle and its replay; a cycle past its salary date is
  /// read-only until the next one starts.
  Future<(CycleRecord, BudgetReplay)> _requireRunning() async {
    final active = await _requireActive();
    final replay = active.replay(_clock());
    if (replay.isFinished) {
      throw const BudgetStorageException(BudgetStorageError.readOnlyCycle);
    }
    return (active, replay);
  }

  Future<RecurringTemplate> _requireScheduleTemplate(int id) async {
    final row = await _requireTemplate(id);
    if (row.cardId != null) {
      throw const BudgetStorageException(BudgetStorageError.paidThroughCard);
    }
    return _toTemplate(row);
  }

  /// The not-yet-planned row [slot] of [t], numbered like a cycle would.
  DueCommitment? _plannedRow(
    RecurringSnapshot snapshot,
    RecurringTemplate t,
    DateTime slot,
    Set<int> openIds,
  ) => RecurringPlanner.rows(
    snapshot,
    t,
    from: snapshot.firstCycleStart ?? t.trackedFrom,
    until: DateTime.utc(9999),
    openCommitmentIds: openIds,
  ).where((d) => d.slot == slot).firstOrNull;

  @override
  Future<void> editScheduleRow(
    int templateId,
    DateTime slot, {
    required int amount,
    required DateTime dueDate,
    required DateTime at,
  }) => _db.transaction(() async {
    _checkPositive(amount);
    final t = await _requireScheduleTemplate(templateId);
    final row = TemplateOccurrence.slotOf(slot);
    final day = dateOnly(dueDate);
    if (day.isBefore(dateOnly(at))) {
      throw const ExpenseDateException(ExpenseDateError.beforeCycle);
    }
    final (active, replay) = await _requireRunning();
    final snapshot = await loadRecurring();
    final mine = snapshot.occurrences.where(
      (o) => o.templateId == templateId && o.slot == row,
    );
    if (mine.any((o) => o.paid)) {
      throw const BudgetStorageException(BudgetStorageError.commitmentClosed);
    }
    final openIds = {for (final c in replay.unpaidCommitments) c.id};
    final open = mine
        .where((o) => o.inActiveCycle && openIds.contains(o.commitmentId))
        .firstOrNull;
    await _db
        .into(_db.scheduleOverrides)
        .insertOnConflictUpdate(
          ScheduleOverridesCompanion.insert(
            templateId: templateId,
            slot: row,
            amount: Value(amount),
            dueDate: Value(day),
          ),
        );
    final inCycle = day.isBefore(replay.salaryDate);
    if (open != null) {
      final stored = active.commitments.firstWhere(
        (c) => c.id == open.commitmentId,
      );
      if (inCycle && amount == stored.amount) {
        await (_db.update(_db.budgetCommitments)
              ..where((c) => c.id.equals(stored.id)))
            .write(BudgetCommitmentsCompanion(dueDate: Value(day)));
        return;
      }
      // Its reserved money changes today: released now, and reserved
      // again at the new amount if it stays in this cycle.
      await _insertEvent(
        active.id,
        BudgetEventKind.commitmentRemoved,
        at,
        commitmentId: stored.id,
      );
      await (_db.update(_db.budgetCommitments)
            ..where((c) => c.id.equals(stored.id)))
          .write(const BudgetCommitmentsCompanion(moved: Value(true)));
      if (inCycle) {
        await _addLater(
          active.id,
          NewCommitment(
            title: stored.title,
            amount: amount,
            templateId: templateId,
            dueDate: day,
            sequence: stored.sequence,
            sequenceTotal: stored.sequenceTotal,
            slot: row,
          ),
          at,
        );
      }
      return;
    }
    if (inCycle) {
      final due = _plannedRow(await loadRecurring(), t, row, openIds);
      if (due != null) await _addLater(active.id, NewCommitment.due(due), at);
    }
  });

  @override
  Future<int> markRowPaid(
    int templateId,
    DateTime slot, {
    required bool outside,
    int? amount,
    required DateTime at,
  }) => _db.transaction(() async {
    final t = await _requireScheduleTemplate(templateId);
    final row = TemplateOccurrence.slotOf(slot);
    final (active, replay) = await _requireRunning();
    _checkExpenseDate(active, at);
    final snapshot = await loadRecurring();
    final mine = snapshot.occurrences.where(
      (o) => o.templateId == templateId && o.slot == row,
    );
    if (mine.any((o) => o.paid)) {
      throw const BudgetStorageException(BudgetStorageError.commitmentClosed);
    }
    final openIds = {for (final c in replay.unpaidCommitments) c.id};
    var id = mine
        .where((o) => o.inActiveCycle && openIds.contains(o.commitmentId))
        .firstOrNull
        ?.commitmentId;
    if (id == null) {
      // Paid early (or a missed row): it joins this cycle to be paid.
      final due =
          _plannedRow(snapshot, t, row, openIds) ??
          (throw const BudgetStorageException(BudgetStorageError.notFound));
      id = await _addLater(
        active.id,
        NewCommitment.due(due),
        at,
        note: _paidEarlyNote,
      );
    }
    if (outside) {
      // Nothing leaves the balance; the reserved money is freed.
      return _insertEvent(
        active.id,
        BudgetEventKind.commitmentPaid,
        at,
        amount: 0,
        commitmentId: id,
      );
    }
    final reserved = (await (_db.select(
      _db.budgetCommitments,
    )..where((c) => c.id.equals(id!))).getSingle()).amount;
    return payCommitment(id, paidAmount: amount ?? reserved, at: at);
  });

  @override
  Future<void> undoRowPaid(int templateId, DateTime slot) =>
      _db.transaction(() async {
        final row = TemplateOccurrence.slotOf(slot);
        final paid =
            await (_db.select(_db.budgetCommitments)..where(
                  (c) =>
                      c.templateId.equals(templateId) &
                      c.slot.equals(row) &
                      c.cardId.isNull(),
                ))
                .get();
        final ids = [for (final c in paid) c.id];
        final payment =
            await (_db.select(_db.budgetEvents)
                  ..where(
                    (e) =>
                        e.kind.equalsValue(BudgetEventKind.commitmentPaid) &
                        e.commitmentId.isIn(ids),
                  )
                  ..orderBy([(e) => OrderingTerm.desc(e.id)]))
                .get();
        if (payment.isEmpty) {
          throw const BudgetStorageException(BudgetStorageError.notFound);
        }
        final event = payment.first;
        final (active, _) = await _requireRunning();
        if (event.cycleId != active.id) {
          throw const BudgetStorageException(BudgetStorageError.readOnlyCycle);
        }
        final commitment = paid.firstWhere((c) => c.id == event.commitmentId);
        await (_db.delete(
          _db.budgetEvents,
        )..where((e) => e.id.equals(event.id))).go();
        // Pulled into the cycle only to be paid: it leaves again, as if it
        // had never been marked.
        final added =
            await (_db.select(_db.budgetEvents)..where(
                  (e) =>
                      e.kind.equalsValue(BudgetEventKind.commitmentAdded) &
                      e.commitmentId.equals(commitment.id),
                ))
                .getSingleOrNull();
        final due = commitment.dueDate == null
            ? null
            : dateOnly(commitment.dueDate!.toUtc());
        final outsideCycle =
            due != null &&
            (due.isBefore(active.cycle.startDate) ||
                !due.isBefore(active.cycle.salaryDate));
        if (added != null &&
            (added.note == _paidEarlyNote ||
                (added.note == null && outsideCycle))) {
          await (_db.delete(
            _db.budgetEvents,
          )..where((e) => e.id.equals(added.id))).go();
          await (_db.delete(
            _db.budgetCommitments,
          )..where((c) => c.id.equals(commitment.id))).go();
        }
      });

  @override
  Future<void> undoPayout(int templateId) => _db.transaction(() async {
    final linked = await (_db.select(
      _db.standalonePayouts,
    )..where((p) => p.templateId.equals(templateId))).getSingleOrNull();
    final income =
        await (_db.select(_db.budgetEvents)
              ..where(
                (e) =>
                    e.kind.equalsValue(BudgetEventKind.extraIncome) &
                    (e.templateId.equals(templateId) |
                        (linked == null
                            ? const Constant(false)
                            : e.payoutId.equals(linked.id))),
              )
              ..orderBy([(e) => OrderingTerm.desc(e.id)]))
            .get();
    if (income.isEmpty) {
      throw const BudgetStorageException(BudgetStorageError.notFound);
    }
    final (active, _) = await _requireRunning();
    if (income.first.cycleId != active.id) {
      throw const BudgetStorageException(BudgetStorageError.readOnlyCycle);
    }
    await (_db.delete(
      _db.budgetEvents,
    )..where((e) => e.id.equals(income.first.id))).go();
  });

  @override
  Future<void> linkPayout(int payoutId, int? templateId) =>
      _db.transaction(() async {
        final payout = await (_db.select(
          _db.standalonePayouts,
        )..where((p) => p.id.equals(payoutId))).getSingleOrNull();
        if (payout == null) {
          throw const BudgetStorageException(BudgetStorageError.notFound);
        }
        if (templateId != null) {
          final t = await _requireTemplate(templateId);
          if (t.type != StoredRecurringType.gam3eya) {
            throw const BudgetStorageException(
              BudgetStorageError.invalidTemplate,
            );
          }
          // One payout per gam3eya.
          await (_db.update(_db.standalonePayouts)
                ..where((p) => p.templateId.equals(templateId)))
              .write(const StandalonePayoutsCompanion(templateId: Value(null)));
        }
        await (_db.update(_db.standalonePayouts)
              ..where((p) => p.id.equals(payoutId)))
            .write(StandalonePayoutsCompanion(templateId: Value(templateId)));
      });

  // ----------------------------------------------------------------- import

  static const salaryDayKey = 'salary_day';
  static const expectedSalaryKey = 'expected_salary';
  static const minimumDailyKey = 'minimum_daily';
  static const lastPaymentKey = 'last_payment';

  @override
  Future<int?> loadLastCardId() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((t) => t.key.equals(lastPaymentKey))).getSingleOrNull();
    return row == null ? null : int.tryParse(row.value);
  }

  @override
  Future<void> saveLastCardId(int? cardId) => _db
      .into(_db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(
          key: lastPaymentKey,
          value: cardId == null ? 'cash' : '$cardId',
        ),
      );

  @override
  Future<SalaryHints> loadSalaryHints() async {
    Future<int?> read(String key) async {
      final row = await (_db.select(
        _db.appSettings,
      )..where((t) => t.key.equals(key))).getSingleOrNull();
      return row == null ? null : int.tryParse(row.value);
    }

    return SalaryHints(
      salaryDay: await read(salaryDayKey),
      expectedSalary: await read(expectedSalaryKey),
      minimumDaily: await read(minimumDailyKey),
    );
  }

  @override
  Future<void> saveSalaryHints({int? expectedSalary, int? minimumDaily}) =>
      _db.transaction(() async {
        for (final (key, value) in [
          (expectedSalaryKey, expectedSalary),
          (minimumDailyKey, minimumDaily),
        ]) {
          if (value == null) continue;
          if (value < 0) throw ArgumentError.value(value, key);
          await _db
              .into(_db.appSettings)
              .insertOnConflictUpdate(
                AppSettingsCompanion.insert(key: key, value: '$value'),
              );
        }
      });

  @override
  Future<ImportResult> importFile(
    ImportFile file, {
    required Set<String> uncheckedIds,
    required DateTime at,
  }) => _db.transaction(() async {
    if (file.problem != null) {
      throw const BudgetStorageException(BudgetStorageError.invalidTemplate);
    }
    final active = await _requireActive();
    final replay = active.replay(_clock());
    if (replay.isFinished) {
      throw const BudgetStorageException(BudgetStorageError.cycleNotFinished);
    }
    final today = dateOnly(at);

    Future<void> save(String key, int? value) async {
      if (value == null) return;
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(key: key, value: '$value'),
          );
    }

    await save(salaryDayKey, file.salaryDay);
    await save(expectedSalaryKey, file.expectedSalary);

    final before = await loadRecurring();
    var imported = 0;
    var alreadyThere = 0;
    for (final item in file.items.where((i) => i.isValid)) {
      final checked = !uncheckedIds.contains(importKey(item));
      final overdue = item.isOverdue(today);
      final exists = switch (item) {
        ImportTemplateItem() => before.importedTemplateIds.contains(
          item.externalId,
        ),
        ImportPayoutItem() => before.importedPayoutIds.contains(
          item.externalId,
        ),
      };
      if (exists) {
        alreadyThere++;
        continue;
      }
      if (!checked && !overdue) continue;
      imported++;
      switch (item) {
        case ImportTemplateItem():
          await _importTemplate(
            item,
            cycleId: active.id,
            salaryDate: replay.salaryDate,
            today: today,
            overdue: overdue,
            checked: checked,
            at: at,
          );
        case ImportPayoutItem():
          await _db
              .into(_db.standalonePayouts)
              .insert(
                StandalonePayoutsCompanion.insert(
                  name: item.name,
                  amount: item.amount,
                  date: item.date,
                  // Unchecked and already past: handled, never expected.
                  handledBefore: Value(overdue && !checked),
                  externalId: Value(item.externalId),
                ),
              );
      }
    }
    return ImportResult(imported: imported, alreadyThere: alreadyThere);
  });

  Future<void> _importTemplate(
    ImportTemplateItem item, {
    required int cycleId,
    required DateTime salaryDate,
    required DateTime today,
    required bool overdue,
    required bool checked,
    required DateTime at,
  }) async {
    final counted = item.months != null;
    // An unchecked overdue month was handled outside Hesba: for
    // installments and gam3eyas it counts as paid.
    final alreadyPaid = overdue && !checked && counted ? 1 : 0;
    final id = await _db
        .into(_db.recurringTemplates)
        .insert(
          RecurringTemplatesCompanion.insert(
            name: item.name,
            type: StoredRecurringType.values.byName(item.type.name),
            amount: item.amount,
            dueDay: item.date.day,
            firstDueMonth: DateTime.utc(item.date.year, item.date.month),
            // Months before today are not tracked, except the overdue one
            // handled right below.
            trackedFrom: overdue ? today : item.date,
            months: Value(item.months),
            alreadyPaid: Value(alreadyPaid),
            externalId: Value(item.externalId),
          ),
        );
    final open = <int>{};
    if (overdue) {
      final due = NewCommitment(
        title: item.name,
        amount: item.amount,
        templateId: id,
        dueDate: item.date,
        sequence: counted ? alreadyPaid + 1 : null,
        sequenceTotal: item.months,
      );
      if (checked) {
        // Unpaid in this cycle, due now.
        open.add(await _addLater(cycleId, due, at));
      } else {
        await _insertNew(cycleId, due, skipped: true);
      }
    }
    final snapshot = await loadRecurring();
    final dueDates = RecurringPlanner.due(
      snapshot.only(id),
      from: today,
      before: salaryDate,
      openCommitmentIds: open,
    );
    for (final d in dueDates) {
      await _addLater(cycleId, NewCommitment.due(d), at);
    }
  }

  Future<RecurringTemplateRow> _requireTemplate(int id) async =>
      await (_db.select(
        _db.recurringTemplates,
      )..where((t) => t.id.equals(id))).getSingleOrNull() ??
      (throw const BudgetStorageException(BudgetStorageError.notFound));

  static RecurringTemplatesCompanion _templateCompanion(TemplateInput i) =>
      RecurringTemplatesCompanion.insert(
        name: i.name.trim(),
        type: StoredRecurringType.values.byName(i.type.name),
        amount: i.amount,
        dueDay: i.dueDay,
        firstDueMonth: DateTime.utc(
          i.firstDueMonth.year,
          i.firstDueMonth.month,
        ),
        trackedFrom: dateOnly(i.firstDueMonth),
        months: Value(i.months),
        alreadyPaid: Value(i.alreadyPaid),
        payoutMonth: Value(
          i.payoutMonth == null
              ? null
              : DateTime.utc(i.payoutMonth!.year, i.payoutMonth!.month),
        ),
        payoutAmount: Value(i.payoutAmount),
        payoutAlreadyReceived: Value(i.payoutAlreadyReceived),
      );

  static void _checkTemplate(TemplateInput i) {
    final counted =
        i.type == RecurringType.installment || i.type == RecurringType.gam3eya;
    final months = i.months;
    final ok =
        i.name.trim().isNotEmpty &&
        i.amount > 0 &&
        i.dueDay >= 1 &&
        i.dueDay <= 31 &&
        (counted
            ? months != null &&
                  months > 0 &&
                  i.alreadyPaid >= 0 &&
                  i.alreadyPaid <= months
            : months == null && i.alreadyPaid == 0) &&
        // A gam3eya's payout is optional (it can be a standalone payout).
        (i.type == RecurringType.gam3eya
            ? (i.payoutMonth == null) == (i.payoutAmount == null) &&
                  (i.payoutAmount ?? 1) > 0
            : i.payoutMonth == null && i.payoutAmount == null);
    if (!ok) {
      throw const BudgetStorageException(BudgetStorageError.invalidTemplate);
    }
  }

  // ----------------------------------------------------------- credit cards

  static void _checkCard(String name, int statementDay, int dueDay) {
    final ok =
        name.trim().isNotEmpty &&
        name.trim().length <= 80 &&
        statementDay >= 1 &&
        statementDay <= 31 &&
        dueDay >= 1 &&
        dueDay <= 31;
    if (!ok) {
      throw const BudgetStorageException(BudgetStorageError.invalidTemplate);
    }
  }

  @override
  Future<int> addCard({
    required String name,
    required int statementDay,
    required int dueDay,
  }) {
    _checkCard(name, statementDay, dueDay);
    return _db
        .into(_db.creditCards)
        .insert(
          CreditCardsCompanion.insert(
            name: name.trim(),
            statementDay: statementDay,
            dueDay: dueDay,
          ),
        );
  }

  @override
  Future<void> updateCard(
    int id, {
    required String name,
    required int statementDay,
    required int dueDay,
  }) => _db.transaction(() async {
    _checkCard(name, statementDay, dueDay);
    await _requireCard(id);
    await (_db.update(_db.creditCards)..where((t) => t.id.equals(id))).write(
      CreditCardsCompanion(
        name: Value(name.trim()),
        statementDay: Value(statementDay),
        dueDay: Value(dueDay),
      ),
    );
  });

  Future<CreditCardRow> _requireCard(int id) async =>
      await (_db.select(
        _db.creditCards,
      )..where((t) => t.id.equals(id))).getSingleOrNull() ??
      (throw const BudgetStorageException(BudgetStorageError.notFound));

  @override
  Future<int> addCardPurchase({
    required int cardId,
    required int amount,
    required DateTime at,
    String? note,
    int? categoryId,
  }) => _db.transaction(() async {
    _checkPositive(amount);
    await _requireCard(cardId);
    final active = await _requireActive();
    _checkExpenseDate(active, at);
    await _requireCategory(categoryId);
    return _insertEvent(
      active.id,
      BudgetEventKind.cardPurchase,
      at,
      amount: amount,
      cardId: cardId,
      note: _cleanNote(note),
      categoryId: categoryId,
    );
  });

  @override
  Future<int> payCard({
    required int cardId,
    required int amount,
    required DateTime at,
  }) => _db.transaction(() async {
    _checkPositive(amount);
    await _requireCard(cardId);
    final active = await _requireActive();
    _checkExpenseDate(active, at);
    // The card may not owe less than zero on the payment's day or on any
    // day after it, so a payment can't come before what it pays for.
    final nextId = active.events.fold(0, (m, e) => e.id > m ? e.id : m) + 1;
    final events = [
      ...active.events,
      CardPaymentEvent(id: nextId, at: at, cardId: cardId, amount: amount),
    ];
    final today = dateOnly(_clock());
    for (var day = dateOnly(at); !day.isAfter(today); day = _nextDay(day)) {
      final owed =
          BudgetCalculator.replay(
            active.cycle,
            events,
            asOf: day,
          ).cardDues[cardId] ??
          0;
      if (owed < 0) {
        throw const BudgetStorageException(BudgetStorageError.overpaysCard);
      }
    }
    return _insertEvent(
      active.id,
      BudgetEventKind.cardPayment,
      at,
      amount: amount,
      cardId: cardId,
    );
  });

  @override
  Future<int> addCardInstallment({
    required int cardId,
    required String name,
    required int monthlyAmount,
    required int months,
    required DateTime at,
  }) => _db.transaction(() async {
    final card = await _requireCard(cardId);
    // The first month shows up on the statement after the purchase.
    final firstStatement = CreditCard.nextDay(
      card.statementDay,
      dateOnly(at).add(const Duration(days: 1)),
    );
    final input = TemplateInput(
      name: name,
      type: RecurringType.installment,
      amount: monthlyAmount,
      dueDay: card.statementDay,
      firstDueMonth: firstStatement,
      months: months,
    );
    _checkTemplate(input);
    final active = await loadActive();
    final replay = active?.replay(_clock());
    final id = await _db
        .into(_db.recurringTemplates)
        .insert(
          _templateCompanion(
            input,
          ).copyWith(trackedFrom: Value(firstStatement), cardId: Value(cardId)),
        );
    if (active != null && replay != null && !replay.isFinished) {
      final snapshot = await loadRecurring();
      final due = RecurringPlanner.due(
        snapshot.only(id),
        from: firstStatement,
        before: replay.salaryDate,
        openCommitmentIds: const {},
      );
      for (final d in due) {
        await _addLater(active.id, NewCommitment.due(d), at);
      }
    }
    return id;
  });

  // ---------------------------------------------------------------- helpers

  Future<CycleRecord> _requireActive() async =>
      await loadActive() ??
      (throw const BudgetStorageException(BudgetStorageError.noActiveCycle));

  // -------------------------------------------------------------- categories

  static const _invalidCategory = BudgetStorageException(
    BudgetStorageError.invalidCategory,
  );

  /// Null is fine (no category); otherwise it must exist and be offered.
  Future<void> _requireCategory(int? id) async {
    if (id != null && await _offeredCategory(id) == null) {
      throw _invalidCategory;
    }
  }

  static String _categoryName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 40) throw _invalidCategory;
    return trimmed;
  }

  static int? _usualAmount(int? amount) {
    if (amount != null && amount <= 0) throw _invalidCategory;
    return amount;
  }

  static void _checkReminder(int minuteOfDay, int weekdays) {
    if (minuteOfDay < 0 || minuteOfDay >= 24 * 60) throw _invalidCategory;
    if (weekdays < 1 || weekdays > CategoryReminder.everyDay) {
      throw _invalidCategory;
    }
  }

  @override
  Future<List<ExpenseCategory>> loadCategories() async {
    final rows =
        await (_db.select(_db.expenseCategories)..orderBy([
              (t) => OrderingTerm.asc(t.position),
              (t) => OrderingTerm.asc(t.id),
            ]))
            .get();
    return [
      for (final r in rows)
        ExpenseCategory(
          id: r.id,
          preset: r.preset,
          name: r.name,
          usualAmount: r.usualAmount,
          archived: r.archived,
        ),
    ];
  }

  @override
  Future<int> addCategory({required String name, int? usualAmount}) =>
      _db.transaction(() async {
        final clean = _categoryName(name);
        final amount = _usualAmount(usualAmount);
        final last = await (_db.selectOnly(
          _db.expenseCategories,
        )..addColumns([_db.expenseCategories.position.max()])).getSingle();
        final position =
            (last.read(_db.expenseCategories.position.max()) ?? -1) + 1;
        return _db
            .into(_db.expenseCategories)
            .insert(
              ExpenseCategoriesCompanion.insert(
                name: Value(clean),
                usualAmount: Value(amount),
                position: Value(position),
              ),
            );
      });

  @override
  Future<void> updateCategory(int id, {String? name, int? usualAmount}) =>
      _db.transaction(() async {
        final row = await (_db.select(
          _db.expenseCategories,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (row == null || row.archived) throw _invalidCategory;
        // Only a preset can go without a name of its own.
        if (name == null && row.preset == null) throw _invalidCategory;
        await (_db.update(
          _db.expenseCategories,
        )..where((t) => t.id.equals(id))).write(
          ExpenseCategoriesCompanion(
            name: Value(name == null ? null : _categoryName(name)),
            usualAmount: Value(_usualAmount(usualAmount)),
          ),
        );
      });

  @override
  Future<void> deleteCategory(int id) => _db.transaction(() async {
    final updated =
        await (_db.update(_db.expenseCategories)..where((t) => t.id.equals(id)))
            .write(const ExpenseCategoriesCompanion(archived: Value(true)));
    if (updated == 0) {
      throw const BudgetStorageException(BudgetStorageError.notFound);
    }
    await (_db.delete(
      _db.categoryReminders,
    )..where((t) => t.categoryId.equals(id))).go();
  });

  @override
  Future<List<CategoryReminder>> loadCategoryReminders() async {
    final rows =
        await (_db.select(_db.categoryReminders)..orderBy([
              (t) => OrderingTerm.asc(t.minuteOfDay),
              (t) => OrderingTerm.asc(t.id),
            ]))
            .get();
    return [
      for (final r in rows)
        CategoryReminder(
          id: r.id,
          categoryId: r.categoryId,
          minuteOfDay: r.minuteOfDay,
          weekdays: r.weekdays,
        ),
    ];
  }

  @override
  Future<int> addCategoryReminder({
    required int categoryId,
    required int minuteOfDay,
    required int weekdays,
  }) => _db.transaction(() async {
    _checkReminder(minuteOfDay, weekdays);
    if (await _offeredCategory(categoryId) == null) throw _invalidCategory;
    return _db
        .into(_db.categoryReminders)
        .insert(
          CategoryRemindersCompanion.insert(
            categoryId: categoryId,
            minuteOfDay: minuteOfDay,
            weekdays: weekdays,
          ),
        );
  });

  @override
  Future<void> updateCategoryReminder(
    int id, {
    required int categoryId,
    required int minuteOfDay,
    required int weekdays,
  }) => _db.transaction(() async {
    _checkReminder(minuteOfDay, weekdays);
    if (await _offeredCategory(categoryId) == null) throw _invalidCategory;
    final updated =
        await (_db.update(
          _db.categoryReminders,
        )..where((t) => t.id.equals(id))).write(
          CategoryRemindersCompanion(
            categoryId: Value(categoryId),
            minuteOfDay: Value(minuteOfDay),
            weekdays: Value(weekdays),
          ),
        );
    if (updated == 0) {
      throw const BudgetStorageException(BudgetStorageError.notFound);
    }
  });

  @override
  Future<void> deleteCategoryReminder(int id) =>
      (_db.delete(_db.categoryReminders)..where((t) => t.id.equals(id))).go();

  Future<ExpenseCategoryRow?> _offeredCategory(int id) async {
    final row = await (_db.select(
      _db.expenseCategories,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null || row.archived ? null : row;
  }

  Future<int> _insertEvent(
    int cycleId,
    BudgetEventKind kind,
    DateTime at, {
    int? amount,
    int? commitmentId,
    StoredIncomeMode? incomeMode,
    DateTime? newSalaryDate,
    String? note,
    int? templateId,
    int? payoutId,
    int? cardId,
    int? categoryId,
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
          templateId: Value(templateId),
          payoutId: Value(payoutId),
          categoryId: Value(categoryId),
          cardId: Value(cardId),
        ),
      );

  static DateTime _nextDay(DateTime day) =>
      DateTime.utc(day.year, day.month, day.day + 1);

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
