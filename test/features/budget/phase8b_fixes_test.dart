import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/backup/backup_service.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/core/db/drift_backup_service.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/budget_repository.dart';
import 'package:hesba/features/budget/domain/recurring.dart';
import 'package:hesba/features/budget/presentation/cubit/budget_cubit.dart';

DateTime dec(int day, [int hour = 12]) => DateTime(2026, 12, day, hour);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late DriftBudgetRepository repo;
  var now = dec(4);

  setUp(() {
    now = dec(4);
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftBudgetRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  Future<void> cycle() => repo.createCycle(
    startDate: dec(1),
    salaryDate: dec(21),
    openingBalance: 1000000,
    emergencyBuffer: 0,
  );

  Matcher overpays() => throwsA(
    isA<BudgetStorageException>().having(
      (e) => e.error,
      'error',
      BudgetStorageError.overpaysCard,
    ),
  );

  group('bug 8: a card payment is checked on its own date', () {
    test('paying before the purchase is refused', () async {
      final card = await repo.addCard(name: 'V', statementDay: 10, dueDay: 28);
      await cycle();
      await repo.addCardPurchase(cardId: card, amount: 30000, at: dec(4, 10));
      expect(
        () => repo.payCard(cardId: card, amount: 30000, at: dec(2)),
        overpays(),
      );
      await repo.payCard(cardId: card, amount: 30000, at: dec(4, 11));
      expect((await repo.loadActive())!.replay(now).cardDues, isEmpty);
    });

    test('a backdated payment may not push a later day below zero', () async {
      final card = await repo.addCard(name: 'V', statementDay: 10, dueDay: 28);
      await cycle();
      await repo.addCardPurchase(cardId: card, amount: 30000, at: dec(2));
      await repo.payCard(cardId: card, amount: 30000, at: dec(4, 9));
      // On Dec 3 the card owes 300, but Dec 4's payment would then be
      // paid twice.
      expect(
        () => repo.payCard(cardId: card, amount: 30000, at: dec(3)),
        overpays(),
      );
      final events = (await repo.loadActive())!.events;
      expect(events.whereType<CardPaymentEvent>(), hasLength(1));
    });
  });

  group('bugs 6 and 7: failures come back as errors', () {
    late BudgetCubit cubit;
    setUp(() => cubit = BudgetCubit(repo, clock: () => now));
    tearDown(() => cubit.close());

    test('a payout received twice reports it', () async {
      await cycle();
      final id = await db
          .into(db.standalonePayouts)
          .insert(
            StandalonePayoutsCompanion.insert(
              name: 'Bonus',
              amount: 50000,
              date: DateTime.utc(2026, 12, 2),
            ),
          );
      final payout = ExpectedPayout(
        name: 'Bonus',
        amount: 50000,
        date: DateTime.utc(2026, 12, 2),
        payoutId: id,
      );
      Future<Object?> receive() => cubit.receivePayout(
        payout: payout,
        amount: 50000,
        mode: IncomeMode.addToBuffer,
        day: now,
      );
      expect(await receive(), isNull);
      expect(await receive(), BudgetStorageError.payoutReceived);
    });

    test('correction and salary date changes report, not throw', () async {
      // No cycle yet.
      expect(
        await cubit.correctBalance(5000),
        BudgetStorageError.noActiveCycle,
      );
      expect(
        await cubit.changeSalaryDate(dec(25)),
        BudgetStorageError.noActiveCycle,
      );
      await cycle();
      expect(await cubit.correctBalance(900000), isNull);
      expect(await cubit.changeSalaryDate(dec(25)), isNull);
    });
  });

  test('bug 9: the launcher shows Hesba, or حسبة in Arabic', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:label="@string/app_name"'));
    String appName(String folder) =>
        RegExp(r'<string name="app_name">([^<]*)</string>')
            .firstMatch(
              File('android/app/src/main/res/$folder/strings.xml')
                  .readAsStringSync(),
            )!
            .group(1)!;
    expect(appName('values'), 'Hesba');
    expect(appName('values-ar'), 'حسبة');
  });

  group('backups say when they were made before restoring', () {
    test('the date of a backup is read without restoring it', () async {
      await cycle();
      final backup = DriftBackupService(db);
      final text = await backup.export();
      final info = backup.inspect(text);
      expect(info.exportedAt, isNotNull);
      expect(
        DateTime.now().toUtc().difference(info.exportedAt!).inMinutes,
        lessThan(5),
      );
      // Older fixtures carry their date too.
      final v7 = backup.inspect(
        File('test/fixtures/backup_v7.json').readAsStringSync(),
      );
      expect(v7.exportedAt, isNotNull);
    });

    test('anything else is refused before asking', () {
      final backup = DriftBackupService(db);
      expect(
        () => backup.inspect('hello'),
        throwsA(
          isA<BackupFormatException>().having(
            (e) => e.reason,
            'reason',
            BackupProblem.notBackup,
          ),
        ),
      );
      expect(
        () => backup.inspect(
          '{"format":"hesba-backup","schemaVersion":999,"tables":{}}',
        ),
        throwsA(
          isA<BackupFormatException>().having(
            (e) => e.reason,
            'reason',
            BackupProblem.newerVersion,
          ),
        ),
      );
    });
  });
}
