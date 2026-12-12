part of 'cycle_setup_cubit.dart';

enum CycleSetupStatus { loading, editing, saving, saved, failure }

class CycleSetupState extends Equatable {
  const CycleSetupState({
    this.status = CycleSetupStatus.loading,
    this.cycle,
    this.errors = const {},
  });

  final CycleSetupStatus status;

  /// The stored cycle, if any. Used to prefill the form and by the summary.
  final Cycle? cycle;

  /// Validation problems from the last save attempt.
  final Set<CycleError> errors;

  CycleSetupState copyWith({
    CycleSetupStatus? status,
    Cycle? cycle,
    Set<CycleError>? errors,
  }) => CycleSetupState(
    status: status ?? this.status,
    cycle: cycle ?? this.cycle,
    errors: errors ?? this.errors,
  );

  @override
  List<Object?> get props => [status, cycle, errors];
}
