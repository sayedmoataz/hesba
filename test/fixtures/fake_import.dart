/// Made-up data for import tests. Never put real financial data here.
const fakeImportJson = '''
{
  "version": 1,
  "salaryDay": 21,
  "expectedSalary": 15000.5,
  "templates": [
    {"id": "t1", "name": "Fake phone", "type": "installment", "amount": 500, "firstDue": "2026-12-02", "months": 3},
    {"id": "t2", "name": "Fake gym", "type": "subscription", "amount": 200, "firstDue": "2026-12-10", "months": null},
    {"id": "t3", "name": "Fake internet", "type": "bill", "amount": "300", "firstDue": "2026-11-28", "months": null},
    {"id": "t4", "name": "Fake laptop", "type": "installment", "amount": 1000, "firstDue": "2027-01-15", "months": 6}
  ],
  "payouts": [
    {"id": "p1", "name": "Fake circle", "amount": 5000, "date": "2026-12-01"},
    {"id": "p2", "name": "Fake bonus", "amount": 2000, "date": "2027-02-01"}
  ]
}
''';
