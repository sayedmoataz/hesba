import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/budget/domain/json_import.dart';
import 'package:hesba/features/budget/domain/recurring.dart';

import '../../fixtures/fake_import.dart';

void main() {
  test('reads the fake file; EGP become piasters', () {
    final file = JsonImportParser.parse(fakeImportJson);
    expect(file.problem, isNull);
    expect(file.salaryDay, 21);
    expect(file.expectedSalary, 1500050);
    expect(file.items, hasLength(6));
    expect(file.items.every((i) => i.isValid), isTrue);

    final phone = file.items.first as ImportTemplateItem;
    expect(phone.externalId, 't1');
    expect(phone.type, RecurringType.installment);
    expect(phone.amount, 50000);
    expect(phone.date, DateTime.utc(2026, 12, 2));
    expect(phone.months, 3);
    expect(phone.isOverdue(DateTime(2026, 12, 4)), isTrue);

    final internet = file.items[2] as ImportTemplateItem;
    expect(internet.amount, 30000);
    expect(internet.months, isNull);

    final bonus = file.items.last as ImportPayoutItem;
    expect(bonus.amount, 200000);
    expect(bonus.isOverdue(DateTime(2026, 12, 4)), isFalse);
  });

  test('a broken file has no items', () {
    for (final text in ['', 'not json', '[1, 2]', '{"templates": 3}']) {
      expect(JsonImportParser.parse(text).problem, ImportProblem.badFile);
    }
  });

  test('bad items are kept with their problem', () {
    const text = '''
{
  "templates": [
    {"name": "No id", "type": "bill", "amount": 1, "firstDue": "2026-12-01"},
    {"id": 7, "name": "Odd type", "type": "loan", "amount": 1, "firstDue": "2026-12-01"},
    {"id": 8, "name": "No months", "type": "installment", "amount": 1, "firstDue": "2026-12-01"},
    {"id": 9, "name": "Bad date", "type": "bill", "amount": 1, "firstDue": "2026-02-30"},
    {"id": 10, "name": "Too precise", "type": "bill", "amount": 1.234, "firstDue": "2026-12-01"},
    {"id": 11, "name": "Zero", "type": "bill", "amount": 0, "firstDue": "2026-12-01"},
    {"id": 12, "name": "Upper case ok", "type": "Gam3eya", "amount": 1, "firstDue": "2026-12-01", "months": 10}
  ]
}
''';
    final items = JsonImportParser.parse(text).items;
    expect(items.map((i) => i.problem), [
      ImportProblem.missingId,
      ImportProblem.badType,
      ImportProblem.badMonths,
      ImportProblem.badDate,
      ImportProblem.badAmount,
      ImportProblem.badAmount,
      null,
    ]);
    expect(items[1].externalId, '7');
  });
}
