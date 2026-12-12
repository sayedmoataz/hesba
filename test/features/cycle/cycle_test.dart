import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/cycle/domain/commitment.dart';
import 'package:hesba/features/cycle/domain/cycle.dart';
import 'package:hesba/features/cycle/domain/cycle_validation.dart';

void main() {
  final today = DateTime.utc(2026, 12, 12);

  Cycle cycle({List<Commitment> commitments = const []}) => Cycle(
    startingBalancePiasters: 1000000,
    startDate: today,
    nextSalaryDate: DateTime.utc(2026, 12, 25),
    emergencyBufferPiasters: 100000,
    commitments: commitments,
  );

  test('spendable excludes unpaid bills and buffer only', () {
    final c = cycle(
      commitments: const [
        Commitment(title: 'Rent', amountPiasters: 300000),
        Commitment(title: 'Gym', amountPiasters: 50000, isPaid: true),
      ],
    );
    expect(c.unpaidCommitmentsPiasters, 300000);
    expect(c.spendablePiasters, 1000000 - 300000 - 100000);
    expect(c.savingsPotPiasters, 0);
  });

  test('daysLeft counts today up to salary day, minimum 1', () {
    final c = cycle();
    expect(c.daysLeft(today), 13);
    expect(c.daysLeft(DateTime(2026, 12, 24, 23, 59)), 1);
    expect(c.daysLeft(DateTime.utc(2026, 12, 26)), 1);
  });

  group('validateCycle', () {
    test('valid input has no errors', () {
      expect(
        validateCycle(
          balancePiasters: 0,
          nextSalaryDate: DateTime.utc(2026, 12, 13),
          bufferPiasters: 0,
          commitments: const [],
          today: today,
        ),
        isEmpty,
      );
    });

    test('reports every problem', () {
      expect(
        validateCycle(
          balancePiasters: null,
          nextSalaryDate: today,
          bufferPiasters: null,
          commitments: const [Commitment(title: ' ', amountPiasters: 100)],
          today: today,
        ),
        {
          CycleError.balanceMissing,
          CycleError.salaryDateNotInFuture,
          CycleError.bufferInvalid,
          CycleError.commitmentInvalid,
        },
      );
    });
  });
}
