import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/cycle/domain/cycle.dart';
import 'package:hesba/features/cycle/domain/cycle_repository.dart';
import 'package:hesba/features/cycle/domain/cycle_validation.dart';
import 'package:hesba/features/cycle/presentation/cubit/cycle_setup_cubit.dart';

class FakeCycleRepository implements CycleRepository {
  Cycle? stored;

  @override
  Future<Cycle?> getActiveCycle() async => stored;

  @override
  Stream<Cycle?> watchActiveCycle() => Stream.value(stored);

  @override
  Future<Cycle> saveCycle(Cycle cycle) async {
    stored = Cycle(
      id: cycle.id ?? 1,
      startingBalancePiasters: cycle.startingBalancePiasters,
      startDate: cycle.startDate,
      balanceRecordedOn: cycle.balanceRecordedOn,
      nextSalaryDate: cycle.nextSalaryDate,
      emergencyBufferPiasters: cycle.emergencyBufferPiasters,
      savingsPotPiasters: cycle.savingsPotPiasters,
      commitments: cycle.commitments,
    );
    return stored!;
  }
}

void main() {
  final now = DateTime(2026, 12, 12, 21, 30);
  late FakeCycleRepository repo;
  setUp(() => repo = FakeCycleRepository());

  CycleSetupCubit build() => CycleSetupCubit(repo, clock: () => now);

  blocTest<CycleSetupCubit, CycleSetupState>(
    'first launch opens the form',
    build: build,
    act: (c) => c.load(),
    expect: () => [
      const CycleSetupState(status: CycleSetupStatus.loading),
      const CycleSetupState(status: CycleSetupStatus.editing),
    ],
  );

  blocTest<CycleSetupCubit, CycleSetupState>(
    'invalid input stays on the form with errors',
    build: build,
    seed: () => const CycleSetupState(status: CycleSetupStatus.editing),
    act: (c) => c.save(
      balance: 'x',
      nextSalaryDate: null,
      emergencyBuffer: '',
      commitments: const [],
    ),
    expect: () => [
      const CycleSetupState(
        status: CycleSetupStatus.editing,
        errors: {CycleError.balanceMissing, CycleError.salaryDateMissing},
      ),
    ],
  );

  blocTest<CycleSetupCubit, CycleSetupState>(
    'valid input is parsed into piasters and saved',
    build: build,
    seed: () => const CycleSetupState(status: CycleSetupStatus.editing),
    act: (c) => c.save(
      balance: '10,000.50',
      nextSalaryDate: DateTime(2026, 12, 25),
      emergencyBuffer: '',
      commitments: const [
        (title: 'Rent', amount: '3000', isPaid: false),
        (title: '', amount: '', isPaid: false), // ignored blank row
      ],
    ),
    expect: () => [
      isA<CycleSetupState>().having(
        (s) => s.status,
        'status',
        CycleSetupStatus.saving,
      ),
      isA<CycleSetupState>().having(
        (s) => s.status,
        'status',
        CycleSetupStatus.saved,
      ),
    ],
    verify: (_) {
      final c = repo.stored!;
      expect(c.startingBalancePiasters, 1000050);
      expect(c.emergencyBufferPiasters, 0);
      expect(c.startDate, DateTime.utc(2026, 12, 12));
      expect(c.balanceRecordedOn, DateTime.utc(2026, 12, 12));
      expect(c.nextSalaryDate, DateTime.utc(2026, 12, 25));
      expect(c.commitments.single.amountPiasters, 300000);
    },
  );
}
