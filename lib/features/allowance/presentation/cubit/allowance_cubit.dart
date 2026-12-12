import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../cycle/domain/cycle.dart';
import '../../domain/allowance.dart';
import '../../domain/expense.dart';
import '../../domain/expense_repository.dart';

part 'allowance_state.dart';

/// Recomputes today's allowance for one cycle whenever expenses change.
class AllowanceCubit extends Cubit<AllowanceState> {
  AllowanceCubit({
    required Cycle cycle,
    required ExpenseRepository expenses,
    DateTime Function()? clock,
  }) : _cycle = cycle, // ignore: prefer_initializing_formals
       _expenses = expenses, // ignore: prefer_initializing_formals
       _clock = clock ?? DateTime.now,
       super(const AllowanceState());

  final Cycle _cycle;
  final ExpenseRepository _expenses;
  final DateTime Function() _clock;

  StreamSubscription<List<Expense>>? _sub;
  List<Expense> _cycleExpenses = const [];

  void start() {
    _sub ??= _expenses.watchSince(_cycle.balanceRecordedOn).listen((list) {
      _cycleExpenses = list;
      _recompute();
    }, onError: (Object _) => emit(state.copyWith(failed: true)));
  }

  /// Call when the app returns to the foreground so a new day is picked up.
  void refresh() {
    if (state.allowance != null) _recompute();
  }

  Future<void> addExpense(int amount, {String? note}) => _expenses.add(
    amount: amount,
    spentAt: _clock(),
    note: (note == null || note.trim().isEmpty) ? null : note.trim(),
  );

  Future<void> deleteExpense(int id) => _expenses.delete(id);

  void _recompute() {
    final now = _clock();
    emit(
      AllowanceState(
        allowance: calculateAllowance(
          cycle: _cycle,
          expenses: _cycleExpenses,
          today: now,
        ),
        todaysExpenses: [
          for (final e in _cycleExpenses)
            if (e.spentAt.year == now.year &&
                e.spentAt.month == now.month &&
                e.spentAt.day == now.day)
              e,
        ],
      ),
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
