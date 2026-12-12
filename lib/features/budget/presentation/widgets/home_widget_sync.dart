import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/home_widget/home_widget_bridge.dart';
import '../../../../core/l10n/l10n.dart';
import '../../domain/widget_forecast.dart';
import '../cubit/budget_cubit.dart';

/// The widget's data: every remaining day of the cycle with its text
/// ready to show. The device picks the entry whose date is today each
/// time it draws, so a late or missed refresh can't leave it a day off.
String homeWidgetSnapshot(BuildContext context, BudgetState state) {
  final l10n = context.l10n;
  String key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  final record = state.record;
  final replay = state.replay;
  final days = record == null || state.status != BudgetStatus.active
      ? const <ForecastDay>[]
      : WidgetForecast.days(record.cycle, record.events, asOf: state.now);
  return jsonEncode({
    'label': l10n.canSpendToday,
    'quickAdd': l10n.quickAddShortcut,
    // Shown on and after the salary date, or with no days left.
    'endText': record == null ? l10n.widgetSetUp : l10n.widgetSalaryDay,
    'salaryDate': replay == null ? null : key(replay.salaryDate),
    'days': [
      for (final d in days)
        {
          'date': key(d.date),
          'amount': context.money(d.canSpend),
          'detail': d.usingBuffer
              ? l10n.widgetUsingBuffer
              : l10n.widgetDaysLeft(context.number(d.daysLeft)),
          'warn': d.usingBuffer,
        },
    ],
  });
}

/// Pushes [homeWidgetSnapshot] to the device whenever it changes: after
/// any entry, at midnight while the app runs, and on a language change.
class HomeWidgetSync extends StatefulWidget {
  const HomeWidgetSync({super.key, required this.child});

  final Widget child;

  @override
  State<HomeWidgetSync> createState() => _HomeWidgetSyncState();
}

class _HomeWidgetSyncState extends State<HomeWidgetSync> {
  String? _last;

  void _sync() {
    final bridge = context.read<HomeWidgetBridge?>();
    if (bridge == null) return;
    final state = context.read<BudgetCubit>().state;
    if (state.status == BudgetStatus.loading) return;
    final snapshot = homeWidgetSnapshot(context, state);
    if (snapshot == _last) return;
    _last = snapshot;
    bridge.update(snapshot);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<BudgetCubit>();
    Localizations.localeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
    return widget.child;
  }
}
