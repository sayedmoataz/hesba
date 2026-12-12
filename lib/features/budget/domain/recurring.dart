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

  /// The template's rows, by their original month, from the first tracked
  /// one on, earliest first. Endless: the caller stops.
  Iterable<DateTime> slots() sync* {
    var month = firstDueMonth;
    while (true) {
      if (!dueDateIn(month).isBefore(trackedFrom)) yield month;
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
    DateTime? slot,
    this.amount = 0,
    this.moved = false,
    this.dropped = false,
    this.paidAmount,
    this.inActiveCycle = false,
  }) : dueDate = dateOnly(dueDate),
       slot = slotOf(slot ?? dueDate);

  final int commitmentId;
  final int templateId;
  final DateTime dueDate;

  /// The row it is: first of the row's original month.
  final DateTime slot;

  /// A payment event exists for it (or, for a card month, it was charged).
  final bool paid;

  /// Reserved amount.
  final int amount;

  /// Removed because the row moved out of its cycle: the row lives on at
  /// its new date, so this doesn't count as handling it.
  final bool moved;

  /// Removed or skipped by the user, or left behind at a cycle's end
  /// without being carried over: the payment moved to a later month.
  final bool dropped;

  /// What was paid; 0 when it was paid outside the balance.
  final int? paidAmount;

  final bool inActiveCycle;

  bool get paidOutside => paid && paidAmount == 0;

  static DateTime slotOf(DateTime d) => DateTime.utc(d.year, d.month);
}

/// A change to one row before it is in a cycle: its amount, its date, or
/// both. The row keeps its [slot], so counts hold when it moves.
class ScheduleOverride {
  ScheduleOverride({
    required this.templateId,
    required DateTime slot,
    this.amount,
    DateTime? dueDate,
  }) : slot = TemplateOccurrence.slotOf(slot),
       dueDate = dueDate == null ? null : dateOnly(dueDate);

  final int templateId;
  final DateTime slot;
  final int? amount;
  final DateTime? dueDate;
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
    this.templateId,
  }) : date = dateOnly(date);

  final int id;
  final String name;
  final int amount;
  final DateTime date;

  /// Already handled before it was imported: never expected.
  final bool handledBefore;

  /// The gam3eya it was linked to: it is that gam3eya's payout.
  final int? templateId;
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
    this.overrides = const [],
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

  /// Changed rows not in a cycle yet.
  final List<ScheduleOverride> overrides;

  ScheduleOverride? override(int templateId, DateTime slot) => overrides
      .where((o) => o.templateId == templateId && o.slot == slot)
      .firstOrNull;

  /// The same history with only [templateId]'s template.
  RecurringSnapshot only(int templateId) => RecurringSnapshot(
    templates: [?template(templateId)],
    occurrences: occurrences,
    overrides: overrides,
    firstCycleStart: firstCycleStart,
  );

  /// The imported payout linked to gam3eya [templateId], if any.
  StandalonePayout? linkedPayout(int templateId) =>
      standalonePayouts.where((p) => p.templateId == templateId).firstOrNull;

  RecurringTemplate? template(int id) =>
      templates.where((t) => t.id == id).firstOrNull;

  /// Payments made: before Hesba plus those paid in a cycle.
  int paidCount(RecurringTemplate t) =>
      t.alreadyPaid +
      _slots(occurrences.where((o) => o.templateId == t.id && o.paid)).length;

  /// Installments and gam3eyas whose last payment was made.
  bool isFinished(RecurringTemplate t) =>
      t.isCounted && paidCount(t) >= t.months!;

  bool payoutReceived(RecurringTemplate t) {
    if (t.payoutAlreadyReceived || receivedPayouts.contains(t.id)) return true;
    final linked = linkedPayout(t.id);
    return linked != null &&
        (linked.handledBefore || receivedStandalone.contains(linked.id));
  }
}

/// A due date to put in a cycle.
class DueCommitment {
  DueCommitment({
    required this.template,
    required DateTime dueDate,
    this.sequence,
    DateTime? slot,
    int? amount,
  }) : dueDate = dateOnly(dueDate),
       slot = TemplateOccurrence.slotOf(slot ?? dueDate),
       amount = amount ?? template.amount;

  final RecurringTemplate template;
  final DateTime dueDate;

  /// The row it is: first of its original month.
  final DateTime slot;

  /// The template's amount, or the row's changed amount.
  final int amount;

  /// "3" in "3 of 12"; null for open-ended templates.
  final int? sequence;

  int? get sequenceTotal => template.months;
  int get templateId => template.id;
  int? get cardId => template.cardId;
  String get title => template.name;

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
  /// which belongs to the next cycle). Only rows with no commitment yet in
  /// any cycle are returned, so a removed or skipped month is not offered
  /// again, and a month the user missed carries over by itself. A row that
  /// was moved comes on its new date.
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
    final end = dateOnly(before);
    final result = [
      for (final t in snapshot.templates)
        if (!t.ended)
          ...rows(
            snapshot,
            t,
            from: from,
            until: end,
            openCommitmentIds: openCommitmentIds,
          ).where((d) => d.dueDate.isBefore(end)),
    ];
    result.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return result;
  }

  /// [t]'s rows with no commitment yet, in their original order, numbered
  /// like the cycles will number them: open-ended ones up to [until] (or
  /// a later row moved before it), counted ones up to the last payment.
  /// Rows dated before [from] are never planned and don't count.
  static Iterable<DueCommitment> rows(
    RecurringSnapshot snapshot,
    RecurringTemplate t, {
    required DateTime from,
    required DateTime until,
    required Set<int> openCommitmentIds,
  }) sync* {
    final start = dateOnly(from);
    final end = dateOnly(until);
    final mine = snapshot.occurrences.where((o) => o.templateId == t.id);
    final handled = _slots(mine.where((o) => !o.moved));
    final counted = _slots(
      mine.where((o) => o.paid || openCommitmentIds.contains(o.commitmentId)),
    );
    final overrides = {
      for (final o in snapshot.overrides)
        if (o.templateId == t.id) _key(o.slot): o,
    };
    final lastOverride = overrides.values
        .map((o) => o.slot)
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    var next = t.alreadyPaid + counted.length;
    var guard = 0;
    for (final slot in t.slots()) {
      if (++guard > 1200) return;
      final natural = t.dueDateIn(slot);
      if (!t.isCounted &&
          !natural.isBefore(end) &&
          (lastOverride == null || slot.isAfter(lastOverride))) {
        return;
      }
      if (handled.contains(_key(slot))) continue;
      final change = overrides[_key(slot)];
      final date = change?.dueDate ?? natural;
      if (date.isBefore(start)) continue;
      if (t.isCounted && next >= t.months!) return;
      next++;
      yield DueCommitment(
        template: t,
        dueDate: date,
        slot: slot,
        sequence: t.isCounted ? next : null,
        amount: change?.amount,
      );
    }
  }

  /// Payouts not received yet, dated before [before], earliest first. A
  /// gam3eya with a linked imported payout expects that one instead.
  static List<ExpectedPayout> expectedPayouts(
    RecurringSnapshot snapshot, {
    required DateTime before,
  }) {
    final end = dateOnly(before);
    final names = {for (final t in snapshot.templates) t.id: t.name};
    return [
      for (final t in snapshot.templates)
        if (t.type == RecurringType.gam3eya &&
            t.payoutDate != null &&
            snapshot.linkedPayout(t.id) == null &&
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
            !_gam3eyaReceived(snapshot, p.templateId) &&
            p.date.isBefore(end))
          ExpectedPayout(
            name: names[p.templateId] ?? p.name,
            amount: p.amount,
            date: p.date,
            payoutId: p.id,
          ),
    ]..sort((a, b) => a.date.compareTo(b.date));
  }
}

/// A linked payout is not expected again once its gam3eya's own payout was
/// received.
bool _gam3eyaReceived(RecurringSnapshot snapshot, int? templateId) {
  if (templateId == null) return false;
  final t = snapshot.template(templateId);
  return t != null &&
      (t.payoutAlreadyReceived || snapshot.receivedPayouts.contains(t.id));
}

int _key(DateTime d) => d.year * 12 + d.month;

Set<int> _slots(Iterable<TemplateOccurrence> occurrences) => {
  for (final o in occurrences) _key(o.slot),
};
