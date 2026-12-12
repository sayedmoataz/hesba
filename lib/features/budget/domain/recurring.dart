import '../../../core/date_only.dart';

enum RecurringType {
  /// N monthly payments, then it ends by itself.
  installment,

  /// Open-ended, the amount is an estimate.
  bill,

  /// Open-ended, fixed amount.
  subscription,

  /// N monthly payments and one payout.
  gam3eya,
}

/// A commitment that comes back every month. Cycles get a copy of each due
/// date when they are created; editing the template changes future cycles
/// only.
class RecurringTemplate {
  RecurringTemplate({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.dueDay,
    required DateTime firstDueMonth,
    required DateTime trackedFrom,
    this.months,
    this.alreadyPaid = 0,
    DateTime? payoutMonth,
    this.payoutAmount,
    this.payoutAlreadyReceived = false,
    this.ended = false,
    this.cardId,
  }) : firstDueMonth = _month(firstDueMonth),
       trackedFrom = dateOnly(trackedFrom),
       payoutMonth = payoutMonth == null ? null : _month(payoutMonth) {
    if (dueDay < 1 || dueDay > 31) {
      throw ArgumentError.value(dueDay, 'dueDay');
    }
  }

  final int id;
  final String name;
  final RecurringType type;

  /// Monthly amount in piasters.
  final int amount;

  /// Day of the month, 1..31. Clamped to the month's length.
  final int dueDay;

  /// Month of the first payment Hesba tracks (first of the month, UTC).
  final DateTime firstDueMonth;

  /// Due dates before this day are never prefilled.
  final DateTime trackedFrom;

  /// Number of payments for installments and gam3eyas; null otherwise.
  final int? months;

  /// Payments made before the template was added to Hesba.
  final int alreadyPaid;

  /// Gam3eya only: the month the user receives the payout.
  final DateTime? payoutMonth;
  final int? payoutAmount;

  /// Gam3eya only: the payout happened before the template was added.
  final bool payoutAlreadyReceived;

  /// Ended by the user: no more due dates.
  final bool ended;

  /// An installment bought on this card: each month moves to the card's
  /// due on its date instead of being paid in cash.
  final int? cardId;

  bool get isCounted => months != null;

  /// The payout's expected date: the payout month's due day.
  DateTime? get payoutDate =>
      payoutMonth == null ? null : dueDateIn(payoutMonth!);

  /// The due date in [month]'s month, with the due day clamped.
  DateTime dueDateIn(DateTime month) {
    final last = DateTime.utc(month.year, month.month + 1, 0).day;
    return DateTime.utc(month.year, month.month, dueDay > last ? last : dueDay);
  }

  /// Due dates from the first tracked month on, earliest first, that are on
  /// or after [from] and before [before].
  Iterable<DateTime> dueDates({
    required DateTime from,
    required DateTime before,
  }) sync* {
    final start = dateOnly(from);
    final end = dateOnly(before);
    var month = firstDueMonth;
    while (true) {
      final due = dueDateIn(month);
      if (!due.isBefore(end)) return;
      if (!due.isBefore(start) && !due.isBefore(trackedFrom)) yield due;
      month = DateTime.utc(month.year, month.month + 1);
    }
  }

  static DateTime _month(DateTime d) => DateTime.utc(d.year, d.month);
}

/// A cycle commitment made from a template, in any cycle.
class TemplateOccurrence {
  TemplateOccurrence({
    required this.commitmentId,
    required this.templateId,
    required DateTime dueDate,
    required this.paid,
  }) : dueDate = dateOnly(dueDate);

  final int commitmentId;
  final int templateId;
  final DateTime dueDate;

  /// A payment event exists for it.
  final bool paid;
}

/// A credit card. Its limit is never part of the balance, so it isn't
/// stored.
class CreditCard {
  const CreditCard({
    required this.id,
    required this.name,
    required this.statementDay,
    required this.dueDay,
  });

  final int id;
  final String name;

  /// Day of the month the statement closes; installment months move to
  /// the card's due on it.
  final int statementDay;

  /// Day of the month the payment is due.
  final int dueDay;

  /// The next [day]-of-month date on or after [from], clamped to the
  /// month's length.
  static DateTime nextDay(int day, DateTime from) {
    final start = dateOnly(from);
    for (var i = 0; i < 2; i++) {
      final month = DateTime.utc(start.year, start.month + i);
      final last = DateTime.utc(month.year, month.month + 1, 0).day;
      final date = DateTime.utc(
        month.year,
        month.month,
        day > last ? last : day,
      );
      if (!date.isBefore(start)) return date;
    }
    throw StateError('unreachable');
  }
}

/// Money expected on a date with no gam3eya template behind it (imported).
class StandalonePayout {
  StandalonePayout({
    required this.id,
    required this.name,
    required this.amount,
    required DateTime date,
    this.handledBefore = false,
  }) : date = dateOnly(date);

  final int id;
  final String name;
  final int amount;
  final DateTime date;

  /// Already handled before it was imported: never expected.
  final bool handledBefore;
}

/// Templates plus what the cycles did with them.
class RecurringSnapshot {
  const RecurringSnapshot({
    this.templates = const [],
    this.occurrences = const [],
    this.receivedPayouts = const {},
    this.standalonePayouts = const [],
    this.receivedStandalone = const {},
    this.importedTemplateIds = const {},
    this.importedPayoutIds = const {},
    this.cards = const [],
    this.firstCycleStart,
  });

  static const empty = RecurringSnapshot();

  final List<RecurringTemplate> templates;
  final List<TemplateOccurrence> occurrences;

  /// Templates whose payout was recorded with "Received".
  final Set<int> receivedPayouts;

  final List<StandalonePayout> standalonePayouts;

  /// Standalone payouts recorded with "Received".
  final Set<int> receivedStandalone;

  /// Ids from imported files already stored.
  final Set<String> importedTemplateIds;
  final Set<String> importedPayoutIds;

  final List<CreditCard> cards;

  CreditCard? card(int id) => cards.where((c) => c.id == id).firstOrNull;

  /// Start of the oldest stored cycle; null before the first one.
  final DateTime? firstCycleStart;

  RecurringTemplate? template(int id) =>
      templates.where((t) => t.id == id).firstOrNull;

  /// Payments made: before Hesba plus those paid in a cycle.
  int paidCount(RecurringTemplate t) =>
      t.alreadyPaid +
      _months(occurrences.where((o) => o.templateId == t.id && o.paid)).length;

  /// Installments and gam3eyas whose last payment was made.
  bool isFinished(RecurringTemplate t) =>
      t.isCounted && paidCount(t) >= t.months!;

  bool payoutReceived(RecurringTemplate t) =>
      t.payoutAlreadyReceived || receivedPayouts.contains(t.id);
}

/// A due date to put in a cycle.
class DueCommitment {
  DueCommitment({
    required this.template,
    required DateTime dueDate,
    this.sequence,
  }) : dueDate = dateOnly(dueDate);

  final RecurringTemplate template;
  final DateTime dueDate;

  /// "3" in "3 of 12"; null for open-ended templates.
  final int? sequence;

  int? get sequenceTotal => template.months;
  int get templateId => template.id;
  int? get cardId => template.cardId;
  String get title => template.name;
  int get amount => template.amount;

  @override
  String toString() => 'DueCommitment(${template.id}, $dueDate, $sequence)';
}

/// A payout not received yet whose date is inside the cycle or earlier:
/// a gam3eya template's, or a standalone one. It never counts in daily
/// until it is received.
class ExpectedPayout {
  const ExpectedPayout({
    required this.name,
    required this.amount,
    required this.date,
    this.templateId,
    this.payoutId,
  });

  final String name;
  final int amount;
  final DateTime date;

  /// Exactly one of these is set.
  final int? templateId;
  final int? payoutId;

  /// Unique among expected payouts, for widget keys.
  String get key => templateId != null ? 't$templateId' : 'p$payoutId';
}

abstract final class RecurringPlanner {
  /// Due dates to put in a cycle running until [before] (the salary date,
  /// which belongs to the next cycle). Only months with no commitment yet in
  /// any cycle are returned, so a removed or skipped month is not offered
  /// again, and a month the user missed carries over by itself.
  ///
  /// [openCommitmentIds] are commitments still waiting to be paid (for the
  /// next cycle: the carried ones the user kept). For installments and
  /// gam3eyas, prefill stops once already paid + paid + open reaches the
  /// number of payments.
  static List<DueCommitment> due(
    RecurringSnapshot snapshot, {
    required DateTime from,
    required DateTime before,
    required Set<int> openCommitmentIds,
  }) {
    final result = <DueCommitment>[];
    for (final t in snapshot.templates) {
      if (t.ended) continue;
      final mine = snapshot.occurrences.where((o) => o.templateId == t.id);
      final handled = _months(mine);
      final counted = _months(
        mine.where((o) => o.paid || openCommitmentIds.contains(o.commitmentId)),
      );
      var next = t.alreadyPaid + counted.length;
      for (final due in t.dueDates(from: from, before: before)) {
        if (handled.contains(_key(due))) continue;
        if (t.isCounted && next >= t.months!) break;
        next++;
        result.add(
          DueCommitment(
            template: t,
            dueDate: due,
            sequence: t.isCounted ? next : null,
          ),
        );
      }
    }
    result.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return result;
  }

  /// Payouts not received yet, dated before [before], earliest first.
  static List<ExpectedPayout> expectedPayouts(
    RecurringSnapshot snapshot, {
    required DateTime before,
  }) {
    final end = dateOnly(before);
    return [
      for (final t in snapshot.templates)
        if (t.type == RecurringType.gam3eya &&
            t.payoutDate != null &&
            !snapshot.payoutReceived(t) &&
            t.payoutDate!.isBefore(end))
          ExpectedPayout(
            name: t.name,
            amount: t.payoutAmount ?? t.amount * (t.months ?? 1),
            date: t.payoutDate!,
            templateId: t.id,
          ),
      for (final p in snapshot.standalonePayouts)
        if (!p.handledBefore &&
            !snapshot.receivedStandalone.contains(p.id) &&
            p.date.isBefore(end))
          ExpectedPayout(
            name: p.name,
            amount: p.amount,
            date: p.date,
            payoutId: p.id,
          ),
    ]..sort((a, b) => a.date.compareTo(b.date));
  }
}

int _key(DateTime d) => d.year * 12 + d.month;

Set<int> _months(Iterable<TemplateOccurrence> occurrences) => {
  for (final o in occurrences) _key(o.dueDate),
};
