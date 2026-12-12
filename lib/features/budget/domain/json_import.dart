import 'dart:convert';

import '../../../core/date_only.dart';
import '../../../core/money/money.dart';
import 'recurring.dart';

/// Why an item (or the whole file) can't be imported.
enum ImportProblem {
  /// Not JSON, or not an object with the expected lists.
  badFile,
  missingId,
  missingName,

  /// Missing, negative or more than two decimals.
  badAmount,
  badType,
  badDate,

  /// Installments and gam3eyas need a number of payments.
  badMonths,
}

/// One template or payout from the file.
sealed class ImportItem {
  const ImportItem({
    required this.externalId,
    required this.name,
    required this.amount,
    required this.date,
    this.problem,
  });

  /// The file's id, so importing the same file twice adds nothing.
  final String externalId;
  final String name;

  /// Piasters.
  final int amount;

  /// First due date (templates) or payout date.
  final DateTime date;
  final ImportProblem? problem;

  bool get isValid => problem == null;

  /// Dated before [today]: goes into the current cycle when checked, or
  /// marks its month as handled when unchecked.
  bool isOverdue(DateTime today) => date.isBefore(dateOnly(today));
}

class ImportTemplateItem extends ImportItem {
  const ImportTemplateItem({
    required super.externalId,
    required super.name,
    required super.amount,
    required super.date,
    required this.type,
    this.months,
    super.problem,
  });

  final RecurringType type;

  /// Null for open-ended bills and subscriptions.
  final int? months;
}

class ImportPayoutItem extends ImportItem {
  const ImportPayoutItem({
    required super.externalId,
    required super.name,
    required super.amount,
    required super.date,
    super.problem,
  });
}

class ImportFile {
  const ImportFile({
    this.problem,
    this.salaryDay,
    this.expectedSalary,
    this.items = const [],
  });

  final ImportProblem? problem;

  /// Day of the month the salary comes, 1..31.
  final int? salaryDay;

  /// Piasters.
  final int? expectedSalary;
  final List<ImportItem> items;
}

/// Reads the import format:
/// `{version, salaryDay, expectedSalary, templates: [{id, name, type,
/// amount, firstDue, months}], payouts: [{id, name, amount, date}]}`.
/// Amounts are EGP and become piasters. A bad item is kept with its
/// [ImportProblem] so the preview can show it; a bad file has no items.
abstract final class JsonImportParser {
  static ImportFile parse(String text) {
    final Object? root;
    try {
      root = jsonDecode(text);
    } on FormatException {
      return const ImportFile(problem: ImportProblem.badFile);
    }
    if (root is! Map<String, Object?>) {
      return const ImportFile(problem: ImportProblem.badFile);
    }
    final templates = root['templates'] ?? const <Object?>[];
    final payouts = root['payouts'] ?? const <Object?>[];
    if (templates is! List || payouts is! List) {
      return const ImportFile(problem: ImportProblem.badFile);
    }
    final salaryDay = _int(root['salaryDay']);
    return ImportFile(
      salaryDay: salaryDay != null && salaryDay >= 1 && salaryDay <= 31
          ? salaryDay
          : null,
      expectedSalary: _money(root['expectedSalary']),
      items: [
        for (final t in templates) _template(t),
        for (final p in payouts) _payout(p),
      ],
    );
  }

  static ImportItem _template(Object? raw) {
    final map = raw is Map<String, Object?> ? raw : const <String, Object?>{};
    final type = _type(map['type']);
    final months = _int(map['months']);
    final counted =
        type == RecurringType.installment || type == RecurringType.gam3eya;
    final common = _common(map, 'firstDue');
    var problem = common.problem;
    if (problem == null && type == null) problem = ImportProblem.badType;
    if (problem == null &&
        ((counted && (months == null || months < 1)) ||
            (map['months'] != null && months == null))) {
      problem = ImportProblem.badMonths;
    }
    return ImportTemplateItem(
      externalId: common.id,
      name: common.name,
      amount: common.amount,
      date: common.date,
      type: type ?? RecurringType.bill,
      // Only installments and gam3eyas count payments.
      months: counted ? months : null,
      problem: problem,
    );
  }

  static ImportItem _payout(Object? raw) {
    final map = raw is Map<String, Object?> ? raw : const <String, Object?>{};
    final common = _common(map, 'date');
    return ImportPayoutItem(
      externalId: common.id,
      name: common.name,
      amount: common.amount,
      date: common.date,
      problem: common.problem,
    );
  }

  static ({
    String id,
    String name,
    int amount,
    DateTime date,
    ImportProblem? problem,
  })
  _common(Map<String, Object?> map, String dateKey) {
    final rawId = map['id'];
    final id = rawId is String || rawId is num ? rawId.toString().trim() : '';
    final rawName = map['name'];
    final name = rawName is String ? rawName.trim() : '';
    final amount = _money(map['amount']);
    final date = _date(map[dateKey]);
    ImportProblem? problem;
    if (id.isEmpty) {
      problem = ImportProblem.missingId;
    } else if (name.isEmpty || name.length > 80) {
      problem = ImportProblem.missingName;
    } else if (amount == null || amount == 0) {
      problem = ImportProblem.badAmount;
    } else if (date == null) {
      problem = ImportProblem.badDate;
    }
    return (
      id: id,
      name: name,
      amount: amount ?? 0,
      date: date ?? DateTime.utc(1970),
      problem: problem,
    );
  }

  static RecurringType? _type(Object? raw) {
    if (raw is! String) return null;
    final key = raw.trim().toLowerCase();
    return RecurringType.values.where((t) => t.name == key).firstOrNull;
  }

  static int? _int(Object? raw) => switch (raw) {
    int v => v,
    double v when v == v.roundToDouble() => v.toInt(),
    _ => null,
  };

  /// EGP (number or text) to piasters, through text so no double math
  /// touches the amount.
  static int? _money(Object? raw) => switch (raw) {
    int v when v >= 0 => v * Money.piastersPerPound,
    double v when v >= 0 => Money.tryParse(v.toString()),
    String v => Money.tryParse(v),
    _ => null,
  };

  /// `YYYY-MM-DD` (a time part is ignored).
  static DateTime? _date(Object? raw) {
    if (raw is! String) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(raw.trim());
    if (match == null) return null;
    final y = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    final d = int.parse(match.group(3)!);
    final date = DateTime.utc(y, m, d);
    // Rejects 2026-02-30 and the like.
    if (date.month != m || date.day != d) return null;
    return date;
  }
}
