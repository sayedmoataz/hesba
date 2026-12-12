import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/features/cycle/data/drift_cycle_repository.dart';
import 'package:hesba/features/cycle/domain/commitment.dart';
import 'package:hesba/features/cycle/domain/cycle.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late DriftCycleRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftCycleRepository(db);
  });
  tearDown(() => db.close());

  final draft = Cycle(
    startingBalancePiasters: 1234567,
    startDate: DateTime.utc(2026, 12, 12),
    nextSalaryDate: DateTime.utc(2026, 12, 25),
    emergencyBufferPiasters: 50000,
    commitments: const [
      Commitment(title: 'Rent', amountPiasters: 400000),
      Commitment(title: 'Internet', amountPiasters: 35000, isPaid: true),
    ],
  );

  test('watchActiveCycle emits after a save', () async {
    final stream = repo.watchActiveCycle();
    expectLater(
      stream.map((c) => c?.startingBalancePiasters),
      emitsInOrder([null, 1234567]),
    );
    await Future<void>.delayed(Duration.zero);
    await repo.saveCycle(draft);
  });

  test('empty database has no active cycle', () async {
    expect(await repo.getActiveCycle(), isNull);
  });

  test('saves and reads back a cycle with commitments', () async {
    final saved = await repo.saveCycle(draft);
    expect(saved.id, isNotNull);
    expect(saved.startingBalancePiasters, 1234567);
    expect(saved.commitments.map((c) => c.title), ['Rent', 'Internet']);
    expect(saved.commitments.last.isPaid, isTrue);
    expect(await repo.getActiveCycle(), saved);
  });

  test('updating replaces commitments without creating a new cycle', () async {
    final first = await repo.saveCycle(draft);
    final updated = await repo.saveCycle(
      Cycle(
        id: first.id,
        startingBalancePiasters: 900000,
        startDate: first.startDate,
        balanceRecordedOn: DateTime.utc(2026, 12, 15),
        nextSalaryDate: first.nextSalaryDate,
        emergencyBufferPiasters: 0,
        savingsPotPiasters: 2500,
        commitments: const [Commitment(title: 'Loan', amountPiasters: 1000)],
      ),
    );
    expect(updated.id, first.id);
    expect(updated.savingsPotPiasters, 2500);
    expect(updated.balanceRecordedOn, DateTime.utc(2026, 12, 15));
    expect(updated.commitments.single.title, 'Loan');
    expect(await db.select(db.cycles).get(), hasLength(1));
    expect(await db.select(db.commitments).get(), hasLength(1));
  });
}
