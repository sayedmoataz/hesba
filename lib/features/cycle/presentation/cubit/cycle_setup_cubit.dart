import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/date_only.dart';
import '../../../../core/money/money.dart';
import '../../domain/commitment.dart';
import '../../domain/cycle.dart';
import '../../domain/cycle_repository.dart';
import '../../domain/cycle_validation.dart';

part 'cycle_setup_state.dart';

/// Raw commitment input from the form, before parsing.
typedef CommitmentInput = ({String title, String amount, bool isPaid});

class CycleSetupCubit extends Cubit<CycleSetupState> {
  CycleSetupCubit(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const CycleSetupState());

  final CycleRepository _repository;
  final DateTime Function() _clock;

  DateTime get today => dateOnly(_clock());

  /// The app clock, injectable in tests. Shared with the allowance.
  DateTime now() => _clock();

  Future<void> load() async {
    emit(state.copyWith(status: CycleSetupStatus.loading));
    try {
      final cycle = await _repository.getActiveCycle();
      emit(
        CycleSetupState(
          // Returning users land on the summary; first launch on the form.
          status: cycle == null
              ? CycleSetupStatus.editing
              : CycleSetupStatus.saved,
          cycle: cycle,
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: CycleSetupStatus.failure));
    }
  }

  /// Back to the form, e.g. from the summary's "Edit" button.
  void edit() =>
      emit(state.copyWith(status: CycleSetupStatus.editing, errors: {}));

  Future<void> save({
    required String balance,
    required DateTime? nextSalaryDate,
    required String emergencyBuffer,
    required List<CommitmentInput> commitments,
  }) async {
    final balancePiasters = Money.tryParse(balance);
    // An empty buffer means "no buffer".
    final bufferPiasters = emergencyBuffer.trim().isEmpty
        ? 0
        : Money.tryParse(emergencyBuffer);
    final parsed = [
      for (final c in commitments)
        // Skip rows the user left completely empty.
        if (c.title.trim().isNotEmpty || c.amount.trim().isNotEmpty)
          Commitment(
            title: c.title.trim(),
            amountPiasters: Money.tryParse(c.amount) ?? 0,
            isPaid: c.isPaid,
          ),
    ];

    final errors = validateCycle(
      balancePiasters: balancePiasters,
      nextSalaryDate: nextSalaryDate,
      bufferPiasters: bufferPiasters,
      commitments: parsed,
      today: today,
    );
    if (errors.isNotEmpty) {
      emit(state.copyWith(status: CycleSetupStatus.editing, errors: errors));
      return;
    }

    final existing = state.cycle;
    emit(state.copyWith(status: CycleSetupStatus.saving, errors: {}));
    try {
      final saved = await _repository.saveCycle(
        Cycle(
          id: existing?.id,
          startingBalancePiasters: balancePiasters!,
          startDate: existing?.startDate ?? today,
          // A changed balance is a fresh reading as of today.
          balanceRecordedOn:
              existing != null &&
                  existing.startingBalancePiasters == balancePiasters
              ? existing.balanceRecordedOn
              : today,
          nextSalaryDate: dateOnly(nextSalaryDate!),
          emergencyBufferPiasters: bufferPiasters!,
          savingsPotPiasters: existing?.savingsPotPiasters ?? 0,
          commitments: parsed,
        ),
      );
      emit(CycleSetupState(status: CycleSetupStatus.saved, cycle: saved));
    } catch (_) {
      emit(state.copyWith(status: CycleSetupStatus.failure));
    }
  }
}
