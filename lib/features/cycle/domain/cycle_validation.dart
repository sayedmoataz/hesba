import '../../../core/date_only.dart';
import 'commitment.dart';

enum CycleError {
  balanceMissing,
  salaryDateMissing,
  salaryDateNotInFuture,
  bufferInvalid,
  commitmentInvalid,
}

/// Checks the raw setup values; returns every problem found.
Set<CycleError> validateCycle({
  required int? balancePiasters,
  required DateTime? nextSalaryDate,
  required int? bufferPiasters,
  required List<Commitment> commitments,
  required DateTime today,
}) {
  final errors = <CycleError>{};
  if (balancePiasters == null) errors.add(CycleError.balanceMissing);
  if (nextSalaryDate == null) {
    errors.add(CycleError.salaryDateMissing);
  } else if (daysBetween(today, nextSalaryDate) < 1) {
    errors.add(CycleError.salaryDateNotInFuture);
  }
  if (bufferPiasters == null) errors.add(CycleError.bufferInvalid);
  if (commitments.any((c) => c.title.trim().isEmpty || c.amountPiasters <= 0)) {
    errors.add(CycleError.commitmentInvalid);
  }
  return errors;
}
