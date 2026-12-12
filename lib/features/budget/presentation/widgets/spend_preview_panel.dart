import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/spend_preview.dart';

/// Computes a preview for an amount typed in a sheet; null when there is
/// nothing to show.
typedef PreviewSpend = SpendPreview? Function(
  int amount,
  DateTime day,
  int? slot,
  int? cardId,
);

/// What an expense would do to today, the pot and the daily, shown before
/// it is saved.
class SpendPreviewPanel extends StatelessWidget {
  const SpendPreviewPanel(this.preview, {super.key});

  final SpendPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = preview;
    final warning = StatusColors.of(context).warning;
    final error = theme.colorScheme.error;

    Widget row(String label, String value, {Color? color, String? key}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(color: color),
                ),
              ),
              Text(
                value,
                key: key == null ? null : Key(key),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

    final before = p.dailyFromTomorrowBefore;
    final after = p.dailyFromTomorrowAfter;
    return Container(
      key: const Key('spendPreview'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (p.overBy > 0)
            row(
              l10n.previewOverBy,
              context.money(p.overBy),
              color: warning,
              key: 'previewOverBy',
            )
          else
            row(
              l10n.previewLeftToday,
              context.money(p.canSpendLeft),
              key: 'previewLeftToday',
            ),
          row(
            l10n.previewPotAfter,
            context.money(p.potAfterToday),
            key: 'previewPot',
          ),
          if (p.changesDaily && before != null && after != null)
            row(
              l10n.previewDailyFromTomorrow,
              '${context.money(before)} → ${context.money(after)}',
              color: warning,
              key: 'previewDaily',
            ),
          if (p.usesBuffer)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                key: const Key('previewBuffer'),
                children: [
                  Icon(Icons.error_outline, color: error, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.previewUsesBuffer,
                      style: theme.textTheme.bodyMedium?.copyWith(color: error),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
