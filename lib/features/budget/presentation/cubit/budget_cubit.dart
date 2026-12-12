import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/date_only.dart';
import '../../domain/budget_calculator.dart';
import '../../domain/budget_repository.dart';
import '../../domain/cycle_rollover.dart';
import '../../domain/expense_date_rule.dart';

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
    required this.now,
  });

  const BudgetState.loading(DateTime now)
    : this._(BudgetStatus.loading, now: now);

  final BudgetStatus status;
  final CycleRecord? record;
  final BudgetReplay? replay;

  /// Set when [status] is [BudgetStatus.ended].
  final CycleRollover? rollover;

  /// The clock time this state was computed at.
  final DateTime now;

  TodayBudget? get today => replay?.today;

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

  StreamSubscription<CycleRecord?>? _subscription;
  Timer? _midnight;
  CycleRecord? _record;
  bool _loaded = false;

  DateTime now() => _clock();

  void start() {
    _subscription?.cancel();
    _subscription = _repository.watchActive().listen(
      (record) {
        _record = record;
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
      emit(BudgetState._(BudgetStatus.noCycle, now: now));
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
          now: now,
        ),
      );
    } else {
      emit(
        BudgetState._(
          BudgetStatus.active,
          record: record,
          replay: replay,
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

  /// Returns null on success, or why the date was refused.
  Future<ExpenseDateError?> addExpense({
    required int amount,
    required DateTime day,
    String? note,
  }) async {
    try {
      await _repository.addExpense(amount: amount, at: _onDay(day), note: note);
      return null;
    } on ExpenseDateException catch (e) {
      return e.error;
    }
  }

  /// Keeps the original time when the day doesn't change.
  Future<ExpenseDateError?> updateExpense({
    required int id,
    required DateTime originalAt,
    required int amount,
    required DateTime day,
    String? note,
  }) async {
    final sameDay = dateOnly(originalAt) == dateOnly(day);
    try {
      await _repository.updateExpense(
        id,
        amount: amount,
        at: sameDay ? originalAt : _onDay(day),
        note: note,
      );
      return null;
    } on ExpenseDateException catch (e) {
      return e.error;
    }
  }

  Future<void> deleteExpense(int id) => _repository.deleteExpense(id);

  Future<BudgetStorageError?> createCycle({
    required DateTime startDate,
    required DateTime salaryDate,
    required int openingBalance,
    required int emergencyBuffer,
    required List<NewCommitment> commitments,
  }) => _guard(
    () => _repository.createCycle(
      startDate: startDate,
      salaryDate: salaryDate,
      openingBalance: openingBalance,
      emergencyBuffer: emergencyBuffer,
      commitments: commitments,
    ),
  );

  Future<BudgetStorageError?> startNextCycle({
    required Set<int> removedCommitmentIds,
    required DateTime startDate,
    required DateTime salaryDate,
    required int openingBalance,
    required int emergencyBuffer,
    required List<NewCommitment> newCommitments,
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
      ),
    );
  }

  /// Saves a salary date change dated now. Also used for "salary not
  /// received yet" after the salary date.
  Future<void> changeSalaryDate(DateTime newSalaryDate) =>
      _repository.changeSalaryDate(newSalaryDate: newSalaryDate, at: _clock());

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
