import '../../../core/date_only.dart';
import 'recurring.dart';

enum ScheduleStatus {
  paid,

  /// In the running cycle (or about to be), due date not passed.
  due,

  /// Due date passed and still unpaid.
  missed,

  /// After the running cycle.
  upcoming,
}

/// One payment of an obligation, or a gam3eya's payout.
class ScheduleRow {
  ScheduleRow({
    required this.template,
    required DateTime slot,
    required DateTime date,
    required this.amount,
    required this.status,
    this.commitmentId,
    this.paidOutside = false,
    this.sequence,
    this.isPayout = false,
    this.payout,
    this.receivedInHesba = false,
  }) : slot = TemplateOccurrence.slotOf(slot),
       date = dateOnly(date);

  final RecurringTemplate template;

  /// First of the row's original month: the row's identity.
  final DateTime slot;
  final DateTime date;
  final int amount;
  final ScheduleStatus status;

  /// Its commitment in a cycle, once it has one.
  final int? commitmentId;
  final bool paidOutside;

  /// "3" in "3 of 12"; null for open-ended templates and payouts.
  final int? sequence;

  final bool isPayout;

  /// The payout to record with Received; null once received.
  final ExpectedPayout? payout;

  /// A payout recorded with Received, not one set up as received before.
  final bool receivedInHesba;

  bool get onCard => template.cardId != null;

  /// Its amount and date can change, and it can be marked paid.
  bool get changeable => !isPayout && !onCard && status != ScheduleStatus.paid;

  /// A payment or payout recorded in Hesba, which can be taken back.
  bool get canUndo =>
      status == ScheduleStatus.paid &&
      !onCard &&
      (isPayout ? receivedInHesba : commitmentId != null);
}

/// Everything with the same name: its rows and how far it got.
class Obligation {
  const Obligation({
    required this.name,
    required this.templates,
    required this.rows,
    required this.paidBefore,
    required this.paidBeforeAmount,
    required this.total,
    required this.paid,
  });

  final String name;
  final List<RecurringTemplate> templates;

  /// Payments and payouts, earliest first.
  final List<ScheduleRow> rows;

  /// Payments made before Hesba.
  final int paidBefore;
  final int paidBeforeAmount;

  /// All payments; null when an open-ended bill or subscription is part
  /// of it.
  final int? total;

  /// Paid so far, before Hesba included.
  final int paid;

  int? get remaining => total == null ? null : total! - paid;

  /// The earliest unpaid payment.
  ScheduleRow? get nextDue => rows
      .where((r) => !r.isPayout && r.status != ScheduleStatus.paid)
      .firstOrNull;

  bool get onCard => templates.every((t) => t.cardId != null);
}

abstract final class ObligationSchedule {
  /// Same name, ignoring case and extra spaces.
  static String key(String name) =>
      name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// Every obligation of [snapshot] as of [today]. [salaryDate] ends the
  /// running cycle (null when none runs); [openCommitmentIds] are its
  /// unpaid commitments. Open-ended templates show [monthsAhead] months.
  static List<Obligation> build(
    RecurringSnapshot snapshot, {
    required DateTime today,
    DateTime? salaryDate,
    required Set<int> openCommitmentIds,
    int monthsAhead = 12,
  }) {
    final day = dateOnly(today);
    final horizon = DateTime.utc(day.year, day.month + monthsAhead, day.day);
    ScheduleStatus statusOf(DateTime date) {
      if (date.isBefore(day)) return ScheduleStatus.missed;
      if (salaryDate != null && date.isBefore(dateOnly(salaryDate))) {
        return ScheduleStatus.due;
      }
      return ScheduleStatus.upcoming;
    }

    final groups = <String, List<RecurringTemplate>>{};
    for (final t in snapshot.templates) {
      groups.putIfAbsent(key(t.name), () => []).add(t);
    }

    final result = <Obligation>[];
    for (final templates in groups.values) {
      final rows = <ScheduleRow>[];
      var total = 0;
      var paid = 0;
      var openEnded = false;
      var paidBefore = 0;
      var paidBeforeAmount = 0;
      for (final t in templates) {
        final payments = <ScheduleRow>[];
        // Rows already in a cycle, one per slot: paid first, then open.
        final bySlot = <DateTime, TemplateOccurrence>{};
        for (final o in snapshot.occurrences) {
          if (o.templateId != t.id || o.moved || o.dropped) continue;
          final open =
              o.inActiveCycle && openCommitmentIds.contains(o.commitmentId);
          if (!o.paid && !open) continue;
          final current = bySlot[o.slot];
          if (current == null || (o.paid && !current.paid)) bySlot[o.slot] = o;
        }
        for (final o in bySlot.values) {
          payments.add(
            ScheduleRow(
              template: t,
              slot: o.slot,
              date: o.dueDate,
              amount: o.paid && !o.paidOutside
                  ? o.paidAmount ?? o.amount
                  : o.amount,
              status: o.paid
                  ? ScheduleStatus.paid
                  : o.dueDate.isBefore(day)
                  ? ScheduleStatus.missed
                  : ScheduleStatus.due,
              commitmentId: o.commitmentId,
              paidOutside: o.paidOutside,
            ),
          );
        }
        if (!t.ended) {
          for (final d in RecurringPlanner.rows(
            snapshot,
            t,
            from: snapshot.firstCycleStart ?? t.trackedFrom,
            until: t.isCounted ? DateTime.utc(9999) : horizon,
            openCommitmentIds: openCommitmentIds,
          )) {
            if (!t.isCounted && !d.dueDate.isBefore(horizon)) continue;
            payments.add(
              ScheduleRow(
                template: t,
                slot: d.slot,
                date: d.dueDate,
                amount: d.amount,
                status: statusOf(d.dueDate),
              ),
            );
          }
        }
        // Numbered by their original months, after the ones before Hesba.
        payments.sort((a, b) => a.slot.compareTo(b.slot));
        for (final (i, r) in payments.indexed) {
          rows.add(
            t.isCounted
                ? ScheduleRow(
                    template: r.template,
                    slot: r.slot,
                    date: r.date,
                    amount: r.amount,
                    status: r.status,
                    commitmentId: r.commitmentId,
                    paidOutside: r.paidOutside,
                    sequence: t.alreadyPaid + i + 1,
                  )
                : r,
          );
        }
        if (t.isCounted) {
          paidBefore += t.alreadyPaid;
          paidBeforeAmount += t.alreadyPaid * t.amount;
          total += t.alreadyPaid * t.amount;
          total += payments.fold(0, (s, r) => s + r.amount);
        } else {
          openEnded = true;
        }
        paid += payments
            .where((r) => r.status == ScheduleStatus.paid)
            .fold(0, (s, r) => s + r.amount);

        final payout = _payoutRow(snapshot, t, statusOf);
        if (payout != null) rows.add(payout);
      }
      paid += paidBeforeAmount;
      rows.sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        return byDate != 0 ? byDate : a.slot.compareTo(b.slot);
      });
      result.add(
        Obligation(
          name: templates.first.name,
          templates: templates,
          rows: rows,
          paidBefore: paidBefore,
          paidBeforeAmount: paidBeforeAmount,
          total: openEnded ? null : total,
          paid: paid,
        ),
      );
    }
    // Unfinished first, by next due date; then the rest by name.
    result.sort((a, b) {
      final an = a.nextDue?.date;
      final bn = b.nextDue?.date;
      if (an != null && bn != null) return an.compareTo(bn);
      if (an != null) return -1;
      if (bn != null) return 1;
      return a.name.compareTo(b.name);
    });
    return result;
  }

  static ScheduleRow? _payoutRow(
    RecurringSnapshot snapshot,
    RecurringTemplate t,
    ScheduleStatus Function(DateTime) statusOf,
  ) {
    if (t.type != RecurringType.gam3eya) return null;
    final linked = snapshot.linkedPayout(t.id);
    final date = linked?.date ?? t.payoutDate;
    if (date == null) return null;
    final amount = linked?.amount ?? t.payoutAmount ?? t.amount * t.months!;
    final received = snapshot.payoutReceived(t);
    final before = t.payoutAlreadyReceived || (linked?.handledBefore ?? false);
    return ScheduleRow(
      template: t,
      slot: date,
      date: date,
      amount: amount,
      status: received ? ScheduleStatus.paid : statusOf(date),
      isPayout: true,
      receivedInHesba:
          received &&
          !before &&
          (snapshot.receivedPayouts.contains(t.id) ||
              (linked != null &&
                  snapshot.receivedStandalone.contains(linked.id))),
      payout: received
          ? null
          : ExpectedPayout(
              name: t.name,
              amount: amount,
              date: date,
              templateId: linked == null ? t.id : null,
              payoutId: linked?.id,
            ),
    );
  }
}
