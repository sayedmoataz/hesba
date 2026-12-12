import 'package:material_ui/material_ui.dart';

import '../../../../core/date_only.dart';
import '../../../../core/l10n/l10n.dart';

/// Picks the day of an entry (expense, payment, income). When that day has
/// balance corrections and [askSlot] is true, also asks whether the entry
/// happened before or after each of them.
class DaySlotField extends StatelessWidget {
  const DaySlotField({
    super.key,
    required this.day,
    required this.firstDay,
    required this.lastDay,
    required this.today,
    required this.corrections,
    required this.slot,
    required this.onDayChanged,
    required this.onSlotChanged,
    this.askSlot = true,
    this.dateError,
    this.slotMissing = false,
  });

  final DateTime day;
  final DateTime firstDay;
  final DateTime lastDay;
  final DateTime today;

  /// Correction times on [day], sorted.
  final List<DateTime> corrections;
  final int? slot;
  final ValueChanged<DateTime> onDayChanged;
  final ValueChanged<int> onSlotChanged;
  final bool askSlot;
  final String? dateError;
  final bool slotMissing;

  static DateTime local(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _pick(BuildContext context) async {
    final first = local(firstDay);
    final last = local(lastDay);
    final current = local(day);
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(first)
          ? first
          : (current.isAfter(last) ? last : current),
      firstDate: first,
      lastDate: last,
      helpText: context.l10n.expenseDate,
    );
    if (picked != null) onDayChanged(local(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isToday = dateOnly(day) == dateOnly(today);
    String time(DateTime t) => TimeOfDay.fromDateTime(t).format(context);

    final showSlots = askSlot && corrections.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: const Key('entryDate'),
          onTap: () => _pick(context),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.expenseDate,
              border: const OutlineInputBorder(),
              errorText: dateError,
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            child: Text(isToday ? l10n.today : context.date(day)),
          ),
        ),
        if (showSlots) ...[
          const SizedBox(height: 12),
          Text(l10n.correctionQuestion, style: theme.textTheme.bodyMedium),
          RadioGroup<int>(
            groupValue: slot,
            onChanged: (v) {
              if (v != null) onSlotChanged(v);
            },
            child: Column(
              children: [
                for (var i = 0; i <= corrections.length; i++)
                  RadioListTile<int>(
                    key: Key('correctionSlot$i'),
                    value: i,
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      i == 0
                          ? l10n.beforeCorrection(time(corrections.first))
                          : i == corrections.length
                          ? l10n.afterCorrection(time(corrections.last))
                          : l10n.betweenCorrections(
                              time(corrections[i - 1]),
                              time(corrections[i]),
                            ),
                    ),
                  ),
              ],
            ),
          ),
          if (slotMissing)
            Text(
              l10n.pickCorrectionSlot,
              key: const Key('slotMissing'),
              style: TextStyle(color: theme.colorScheme.error),
            ),
        ],
      ],
    );
  }
}
