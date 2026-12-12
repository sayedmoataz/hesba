import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/backup/backup_service.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/core/db/drift_backup_service.dart';
import 'package:hesba/core/settings/settings_store.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:hesba/features/budget/domain/budget_repository.dart';
import 'package:hesba/features/budget/domain/recurring.dart';

DateTime dec(int day, [int hour = 12]) => DateTime(2026, 12, day, hour);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final now = dec(4);
  late AppDatabase source;
  late AppDatabase target;

  setUp(() {
    source = AppDatabase(NativeDatabase.memory());
    target = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() async {
    await source.close();
    await target.close();
  });

  /// A cycle with a bill, an expense, a template, a card purchase and a
  /// setting: one row in most tables.
  Future<void> fill(AppDatabase db) async {
    final repo = DriftBudgetRepository(db, clock: () => now);
    final card = await repo.addCard(name: 'Visa', statementDay: 25, dueDay: 15);
    await repo.createCycle(
      startDate: dec(1),
      salaryDate: dec(21),
      openingBalance: 900000,
      emergencyBuffer: 100000,
      commitments: const [NewCommitment(title: 'Rent', amount: 50000)],
      cardDues: {card: 20000},
    );
    await repo.addExpense(amount: 1250, at: dec(2), note: 'Lunch');
    await repo.addCardPurchase(cardId: card, amount: 30000, at: now);
    await repo.addTemplate(
      TemplateInput(
        name: 'Phone',
        type: RecurringType.installment,
        amount: 40000,
        dueDay: 10,
        firstDueMonth: DateTime.utc(2027, 1),
        months: 6,
      ),
      at: now,
    );
    await DriftSettingsStore(db).write('theme_mode', 'dark');
  }

  test('restores exactly what was exported', () async {
    await fill(source);
    final text = await DriftBackupService(source).export();
    await DriftBackupService(target).restore(text);

    final from = DriftBudgetRepository(source, clock: () => now);
    final to = DriftBudgetRepository(target, clock: () => now);
    final a = (await from.loadActive())!.replay(now);
    final b = (await to.loadActive())!.replay(now);
    expect(b.today!.canSpend, a.today!.canSpend);
    expect(b.cardDues, a.cardDues);
    expect((await to.loadRecurring()).templates.single.name, 'Phone');
    expect(await DriftSettingsStore(target).read('theme_mode'), 'dark');
    // Same rows, so a second export is identical apart from the time.
    final again = jsonDecode(await DriftBackupService(target).export());
    expect(again['tables'], jsonDecode(text)['tables']);
  });

  test('replaces data that was already there', () async {
    await fill(target);
    final empty = await DriftBackupService(source).export();
    await DriftBackupService(target).restore(empty);
    expect(await DriftBudgetRepository(target).loadActive(), isNull);
  });

  test('rejects text that is not a backup and changes nothing', () async {
    await fill(target);
    final service = DriftBackupService(target);
    Future<BackupProblem?> problem(String text) async {
      try {
        await service.restore(text);
        return null;
      } on BackupFormatException catch (e) {
        return e.reason;
      }
    }

    expect(await problem('hello'), BackupProblem.notBackup);
    expect(
      await problem('{"version":1,"templates":[]}'),
      BackupProblem.notBackup,
    );
    final good = jsonDecode(await service.export()) as Map<String, dynamic>;
    expect(
      await problem(jsonEncode({...good, 'schemaVersion': 99})),
      BackupProblem.newerVersion,
    );
    final broken = jsonDecode(jsonEncode(good)) as Map<String, dynamic>;
    (broken['tables']['budget_events'] as List).add({'nope': 1});
    expect(await problem(jsonEncode(broken)), BackupProblem.invalidData);
    final missing = jsonDecode(jsonEncode(good)) as Map<String, dynamic>;
    (missing['tables'] as Map).remove('budget_events');
    expect(await problem(jsonEncode(missing)), BackupProblem.invalidData);
    final badRow = jsonDecode(jsonEncode(good)) as Map<String, dynamic>;
    (badRow['tables']['budget_cycles'] as List).first['emergency_buffer'] = -5;
    expect(await problem(jsonEncode(badRow)), BackupProblem.invalidData);

    final active = await DriftBudgetRepository(
      target,
      clock: () => now,
    ).loadActive();
    expect(active, isNotNull);
    expect(active!.cycle.emergencyBuffer, 100000);
  });
}
