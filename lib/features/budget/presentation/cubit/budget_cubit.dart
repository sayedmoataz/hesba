import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/date_only.dart';
import '../../domain/affordability.dart';
import '../../domain/budget_calculator.dart';
import '../../domain/budget_event.dart';
import '../../domain/correction_slots.dart';
import '../../domain/budget_repository.dart';
import '../../domain/cycle_rollover.dart';
import '../../domain/expense_date_rule.dart';
import '../../domain/json_import.dart';
import '../../domain/obligation_schedule.dart';
import '../../domain/recurring.dart';
import '../../domain/spend_preview.dart';

enum BudgetStatus {
  loading,
  failure,

  /// No cycle yet: first launch.
  noCycle,

  /// The active cycle is running.
  active,

  /// The salary date came: set up the next cycle.
  ended,
}

class BudgetState {
  const BudgetState._(
    this.status, {
    this.record,
    this.replay,
    this.rollover,
    this.recurring = RecurringSnapshot.empty,
    required this.now,
  });

  const BudgetState.loading(DateTime now)
    : this._(BudgetStatus.loading, now: now);

  final BudgetStatus status;
  final CycleRecord? record;
  final BudgetReplay? replay;

  /// Set when [status] is [BudgetStatus.ended].
  final CycleRollover? rollover;

  /// Recurring templates and their history.
  final RecurringSnapshot recurring;

  /// The clock time this state was computed at.
  final DateTime now;

  TodayBudget? get today => replay?.today;

  /// Gam3eya payouts dated inside the active cycle or earlier and not
  /// received yet.
  List<ExpectedPayout> get expectedPayouts => replay == null
      ? const []
      : RecurringPlanner.expectedPayouts(recurring, before: replay!.salaryDate);

  DateTime get todayDate => dateOnly(now);
}

/// Keeps the active cycle replayed against the clock. Re-replays on every
/// stored change, at midnight, and when [refresh] is called (app resumed).
class BudgetCubit extends Cubit<BudgetState> {
  BudgetCubit(
    this._repository, {
    DateTime Function()? clock,
    this.refreshAtMidnight = true,
  }) : _clock = clock ?? DateTime.now,
       super(BudgetState.loading((clock ?? DateTime.now)()));

  final BudgetRepository _repository;
  final DateTime Function() _clock;
  final bool refreshAtMidnight;

  StreamSubscription<void>? _subscription;
  Timer? _midnight;
  CycleRecord? _record;
  RecurringSnapshot _recurring = RecurringSnapshot.empty;
  bool _loaded = false;

  DateTime now() => _clock();

  void start() {
    _subscription?.cancel();
    _subscription = _repository
        .watchActive()
        .asyncMap((record) async {
          _recurring = await _repository.loadRecurring();
          _record = record;
        })
        .listen(
          (_) {
            _loaded = true;
            refresh();
          },
          onError: (Object _) =>
              emit(BudgetState._(BudgetStatus.failure, now: _clock())),
        );
    _scheduleMidnight();
  }

  /// Replays again with the current time.
  void refresh() {
    if (!_loaded || isClosed) return;
    final now = _clock();
    final record = _record;
    if (record == null) {
      emit(
        BudgetState._(BudgetStatus.noCycle, recurring: _recurring, now: now),
      );
      return;
    }
    final replay = record.replay(now);
    if (replay.isFinished) {
      emit(
        BudgetState._(
          BudgetStatus.ended,
          record: record,
          replay: replay,
          rollover: CycleRolloverPlanner.plan(replay),
          recurring: _recurring,
          now: now,
        ),
      );
    } else {
      emit(
        BudgetState._(
          BudgetStatus.active,
          record: record,
          replay: replay,
          recurring: _recurring,
          now: now,
        ),
      );
    }
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    if (!refreshAtMidnight) return;
    final now = _clock();
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(next.difference(now) + const Duration(seconds: 1), () {
      refresh();
      _scheduleMidnight();
    });
  }

  /// [day] is the chosen calendar day; the time is the clock's time of day,
  /// so same-day order follows when things were logged.
  DateTime _onDay(DateTime day) {
    final now = _clock();
    return DateTime(
      day.year,
      day.month,
      day.day,
      now.hour,
      now.minute,
      now.second,
    );
  }

  /// Times of the balance corrections on [day] in the active cycle.
  List<DateTime> correctionsOn(DateTime day) =>
      correctionTimesOn(state.record?.events ?? const [], day);

  /// The time for an entry on [day]: placed in [correctionSlot] when the day
  /// has corrections, otherwise the clock's time of day.
  DateTime _entryTime(DateTime day, int? correctionSlot) {
    final corrections = correctionsOn(day);
    if (correctionSlot != null && corrections.isNotEmpty) {
      return timeAmongCorrections(corrections, correctionSlot);
    }
    return _onDay(day);
  }

  Future<ExpenseDateError?> _dated(Future<Object?> Function() action) async {
    try {
      await action();
      return null;
    } on ExpenseDateException catch (e) {
      return e.error;
    }
  }

  /// Returns null on success, or why the date was refused.
  Future<ExpenseDateError?> addExpense({
    required int amount,
    required DateTime day,
    String? note,
    int? correctionSlot,
    int? categoryId,
  }) => _dated(
    () => _repository.addExpense(
      amount: amount,
      at: _entryTime(day, correctionSlot),
      note: note,
      categoryId: categoryId,
    ),
  );

  /// Keeps the original time when the day doesn't change and no correction
  /// slot is given.
  Future<ExpenseDateError?> updateExpense({
    required int id,
    required DateTime originalAt,
    required int amount,
    required DateTime day,
    String? note,
    int? correctionSlot,
    int? categoryId,
  }) {
    final keepTime =
        dateOnly(originalAt) == dateOnly(day) && correctionSlot == null;
    return _dated(
      () => _repository.updateExpense(
        id,
        amount: amount,
        at: keepTime ? originalAt : _entryTime(day, correctionSlot),
        note: note,
        categoryId: categoryId,
      ),
    );
  }

  /// "What if I spend [amount] on [day]?" Nothing is saved. [replacing]
  /// previews an edit of that expense (keeping its time on its own day).
  SpendPreview? previewSpend({
    required int amount,
    required DateTime day,
    int? correctionSlot,
    int? cardId,
    ExpenseEvent? replacing,
  }) {
    final record = state.record;
    if (record == null || state.status != BudgetStatus.active) return null;
    final keepTime =
        replacing != null &&
        dateOnly(replacing.at) == dateOnly(day) &&
        correctionSlot == null;
    return SpendPreviewer.preview(
      record.cycle,
      record.events,
      asOf: _clock(),
      amount: amount,
      at: keepTime ? replacing.at : _entryTime(day, correctionSlot),
      cardId: cardId,
      replacingId: replacing?.id,
    );
  }

  /// Quick add: a cash expense or a card purchase, remembering how it was
  /// paid for next time. Returns the new entry's id, or why the date was
  /// refused.
  Future<({int? id, ExpenseDateError? error})> quickAdd({
    required int amount,
    required DateTime day,
    String? note,
    int? correctionSlot,
    int? cardId,
    int? categoryId,
  }) async {
    final at = _entryTime(day, correctionSlot);
    final int id;
    try {
      id = cardId != null
          ? await _repository.addCardPurchase(
              cardId: cardId,
              amount: amount,
              at: at,
              note: note,
              categoryId: categoryId,
            )
          : await _repository.addExpense(
              amount: amount,
              at: at,
              note: note,
              categoryId: categoryId,
            );
    } on ExpenseDateException catch (e) {
      return (id: null, error: e.error);
    }
    try {
      await _repository.saveLastCardId(cardId);
    } catch (_) {
      // Only a convenience.
    }
    return (id: id, error: null);
  }

  Future<int?> loadLastCardId() async {
    try {
      return await _repository.loadLastCardId();
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteExpense(int id) => _repository.deleteExpense(id);

  /// Deletes an expense, payment, income or correction.
  Future<void> deleteEntry(int id) => _repository.deleteEntry(id);

  Future<ExpenseDateError?> payCommitment({
    required int commitmentId,
    required int paidAmount,
    required DateTime day,
    int? correctionSlot,
  }) => _dated(
    () => _repository.payCommitment(
      commitmentId,
      paidAmount: paidAmount,
      at: _entryTime(day, correctionSlot),
    ),
  );

  Future<ExpenseDateError?> addIncome({
    required int amount,
    required IncomeMode mode,
    required DateTime day,
    int? correctionSlot,
  }) => _dated(
    () => _repository.addIncome(
      amount: amount,
      mode: mode,
      at: _entryTime(day, correctionSlot),
    ),
  );

  /// Saves the money the user has right now.
  /// Returns null on success, or why it wasn't saved.
  Future<BudgetStorageError?> correctBalance(int actualBalance) => _guard(
    () =>
        _repository.correctBalance(actualBalance: actualBalance, at: _clock()),
  );

  /// Adds a bill today; its amount is reserved out of the pot.
  Future<BudgetStorageError?> addCommitment({
    required String title,
    required int amount,
  }) => _guard(
    () => _repository.addCommitment(title: title, amount: amount, at: _clock()),
  );

  /// Removes an unpaid bill today; its money goes into the pot.
  Future<BudgetStorageError?> removeCommitment(int id) =>
      _guard(() => _repository.removeCommitment(id, at: _clock()));

  Future<BudgetStorageError?> createCycle({
    required DateTime startDate,
    required DateTime salaryDate,
    required int openingBalance,
    required int emergencyBuffer,
    required List<NewCommitment> commitments,
    List<NewCommitment> skipped = const [],
    Map<int, int> cardDues = const {},
  }) => _guard(
    () => _repository.createCycle(
      startDate: startDate,
      salaryDate: salaryDate,
      openingBalance: openingBalance,
      emergencyBuffer: emergencyBuffer,
      commitments: commitments,
      skipped: skipped,
      cardDues: cardDues,
    ),
  );

  Future<BudgetStorageError?> startNextCycle({
    required Set<int> removedCommitmentIds,
    required DateTime startDate,
    required DateTime salaryDate,
    required int openingBalance,
    required int emergencyBuffer,
    required List<NewCommitment> newCommitments,
    List<NewCommitment> skipped = const [],
    Map<int, int>? cardDues,
  }) {
    final replay = state.replay;
    if (state.status != BudgetStatus.ended || replay == null) {
      return Future.value(BudgetStorageError.cycleNotFinished);
    }
    return _guard(
      () => _repository.startNextCycle(
        rollover: CycleRolloverPlanner.plan(
          replay,
          deletedCommitmentIds: removedCommitmentIds,
        ),
        startDate: startDate,
        salaryDate: salaryDate,
        openingBalance: openingBalance,
        emergencyBuffer: emergencyBuffer,
        newCommitments: newCommitments,
        skipped: skipped,
        cardDues: cardDues,
      ),
    );
  }

  // ------------------------------------------------------------ credit cards

  Future<BudgetStorageError?> addCard({
    required String name,
    required int statementDay,
    required int dueDay,
  }) => _guard(
    () => _repository.addCard(
      name: name,
      statementDay: statementDay,
      dueDay: dueDay,
    ),
  );

  Future<BudgetStorageError?> updateCard(
    int id, {
    required String name,
    required int statementDay,
    required int dueDay,
  }) => _guard(
    () => _repository.updateCard(
      id,
      name: name,
      statementDay: statementDay,
      dueDay: dueDay,
    ),
  );

  Future<ExpenseDateError?> addCardPurchase({
    required int cardId,
    required int amount,
    required DateTime day,
    String? note,
    int? correctionSlot,
    int? categoryId,
  }) => _dated(
    () => _repository.addCardPurchase(
      cardId: cardId,
      amount: amount,
      at: _entryTime(day, correctionSlot),
      note: note,
      categoryId: categoryId,
    ),
  );

  /// Returns null on success. A payment above what is owed is refused.
  Future<Object?> payCard({
    required int cardId,
    required int amount,
    required DateTime day,
    int? correctionSlot,
  }) async {
    try {
      await _repository.payCard(
        cardId: cardId,
        amount: amount,
        at: _entryTime(day, correctionSlot),
      );
      return null;
    } on ExpenseDateException catch (e) {
      return e.error;
    } on BudgetStorageException catch (e) {
      return e.error;
    }
  }

  Future<BudgetStorageError?> addCardInstallment({
    required int cardId,
    required String name,
    required int monthlyAmount,
    required int months,
  }) => _guard(
    () => _repository.addCardInstallment(
      cardId: cardId,
      name: name,
      monthlyAmount: monthlyAmount,
      months: months,
      at: _clock(),
    ),
  );

  /// Template due dates for a new cycle from [startDate] until
  /// [salaryDate]. For the next cycle, [keptCarriedIds] are the carried
  /// commitments the user kept; months missed earlier are offered too.
  /// [skipped] are due dates the user already removed on the setup screen.
  List<DueCommitment> dueForNewCycle({
    required DateTime startDate,
    required DateTime salaryDate,
    Set<int> keptCarriedIds = const {},
    Iterable<DueCommitment> skipped = const [],
  }) {
    final recurring = state.recurring;
    final first = recurring.firstCycleStart;
    final isNext = state.status == BudgetStatus.ended && first != null;
    return RecurringPlanner.due(
      // Due dates skipped on the setup screen count as handled, so a freed
      // installment payment can move to a later month in the same cycle.
      RecurringSnapshot(
        templates: recurring.templates,
        overrides: recurring.overrides,
        occurrences: [
          ...recurring.occurrences,
          for (final d in skipped)
            TemplateOccurrence(
              commitmentId: -1,
              templateId: d.templateId,
              dueDate: d.dueDate,
              slot: d.slot,
              paid: false,
            ),
        ],
      ),
      from: isNext ? first : startDate,
      before: salaryDate,
      openCommitmentIds: keptCarriedIds,
    );
  }

  Future<SalaryHints> loadSalaryHints() async {
    try {
      return await _repository.loadSalaryHints();
    } catch (_) {
      return const SalaryHints();
    }
  }

  Future<void> saveSalaryHints({int? expectedSalary, int? minimumDaily}) async {
    try {
      await _repository.saveSalaryHints(
        expectedSalary: expectedSalary,
        minimumDaily: minimumDaily,
      );
    } catch (_) {
      // Only a convenience: the check itself still works.
    }
  }

  /// "Can I afford it?" for the running cycle; null when no cycle runs.
  AffordabilityResult? checkAffordability(AffordabilityInput input) {
    final replay = state.replay;
    if (state.status != BudgetStatus.active || replay == null) return null;
    return AffordabilityCalculator.check(
      input,
      replay: replay,
      recurring: state.recurring,
      openCommitmentIds: {for (final c in replay.unpaidCommitments) c.id},
    );
  }

  /// Every obligation's schedule as of now.
  List<Obligation> obligations() {
    final replay = state.replay;
    final running = state.status == BudgetStatus.active && replay != null;
    return ObligationSchedule.build(
      state.recurring,
      today: _clock(),
      salaryDate: running ? replay.salaryDate : null,
      openCommitmentIds: {
        if (running)
          for (final c in replay.unpaidCommitments) c.id,
      },
    );
  }

  /// Returns null on success, or why it was refused.
  Future<Object?> editScheduleRow(
    ScheduleRow row, {
    required int amount,
    required DateTime dueDate,
  }) async {
    try {
      await _repository.editScheduleRow(
        row.template.id,
        row.slot,
        amount: amount,
        dueDate: dueDate,
        at: _clock(),
      );
      return null;
    } on BudgetStorageException catch (e) {
      return e.error;
    } on ExpenseDateException catch (e) {
      return e.error;
    }
  }

  /// [outside]: paid outside this balance, no cash moves. Otherwise
  /// [amount] is paid from the balance today.
  Future<Object?> markRowPaid(
    ScheduleRow row, {
    required bool outside,
    int? amount,
  }) async {
    try {
      await _repository.markRowPaid(
        row.template.id,
        row.slot,
        outside: outside,
        amount: amount,
        at: _clock(),
      );
      return null;
    } on BudgetStorageException catch (e) {
      return e.error;
    } on ExpenseDateException catch (e) {
      return e.error;
    }
  }

  /// Undoes a paid row or a received payout. Null on success.
  Future<BudgetStorageError?> undoRow(ScheduleRow row) => _guard(
    () => row.isPayout
        ? _repository.undoPayout(row.template.id)
        : _repository.undoRowPaid(row.template.id, row.slot),
  );

  Future<BudgetStorageError?> linkPayout(int payoutId, int? templateId) =>
      _guard(() => _repository.linkPayout(payoutId, templateId));

  Future<BudgetStorageError?> addTemplate(TemplateInput input) =>
      _guard(() => _repository.addTemplate(input, at: _clock()));

  Future<BudgetStorageError?> updateTemplate(int id, TemplateInput input) =>
      _guard(() => _repository.updateTemplate(id, input));

  Future<BudgetStorageError?> endTemplate(int id) =>
      _guard(() => _repository.endTemplate(id));

  /// Returns null on success, an [ExpenseDateError] for a refused date, or
  /// a [BudgetStorageError] (e.g. already received).
  Future<Object?> receivePayout({
    required ExpectedPayout payout,
    required int amount,
    required IncomeMode mode,
    required DateTime day,
    int? correctionSlot,
  }) async {
    try {
      await _repository.receivePayout(
        templateId: payout.templateId,
        payoutId: payout.payoutId,
        amount: amount,
        mode: mode,
        at: _entryTime(day, correctionSlot),
      );
      return null;
    } on ExpenseDateException catch (e) {
      return e.error;
    } on BudgetStorageException catch (e) {
      return e.error;
    }
  }

  /// Reads a pasted file for the import preview.
  ImportFile parseImport(String text) => JsonImportParser.parse(text);

  /// True when an item with the same id was imported before.
  bool alreadyImported(ImportItem item) => switch (item) {
    ImportTemplateItem() => state.recurring.importedTemplateIds.contains(
      item.externalId,
    ),
    ImportPayoutItem() => state.recurring.importedPayoutIds.contains(
      item.externalId,
    ),
  };

  Future<ImportResult?> importFile(
    ImportFile file, {
    required Set<String> uncheckedIds,
  }) async {
    try {
      return await _repository.importFile(
        file,
        uncheckedIds: uncheckedIds,
        at: _clock(),
      );
    } on BudgetStorageException {
      return null;
    }
  }

  /// Saves a salary date change dated now. Also used for "salary not
  /// received yet" after the salary date.
  /// Returns null on success, or why it wasn't saved.
  Future<BudgetStorageError?> changeSalaryDate(DateTime newSalaryDate) =>
      _guard(
        () => _repository.changeSalaryDate(
          newSalaryDate: newSalaryDate,
          at: _clock(),
        ),
      );

  /// Typo fix: the whole cycle is replayed from day 1.
  Future<void> fixCycleSetup({
    required int openingBalance,
    required int emergencyBuffer,
  }) => _repository.fixCycleSetup(
    openingBalance: openingBalance,
    emergencyBuffer: emergencyBuffer,
  );

  Future<BudgetStorageError?> _guard(Future<Object?> Function() action) async {
    try {
      await action();
      return null;
    } on BudgetStorageException catch (e) {
      return e.error;
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _midnight?.cancel();
    return super.close();
  }
}
