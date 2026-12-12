import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/reminder/reminder_scheduler.dart';
import '../../../budget/domain/reminder_rule.dart';
import '../../../budget/presentation/cubit/budget_cubit.dart';
import '../cubit/reminder_cubit.dart';

/// Keeps the device's reminder in step with the app: the switch, time and
/// language, and whether today has anything logged (so deleting today's
/// only expense brings today's reminder back).
class ReminderSync extends StatefulWidget {
  const ReminderSync({super.key, required this.child});

  final Widget child;

  @override
  State<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends State<ReminderSync> {
  Object? _lastConfig;
  Object? _lastLogged;

  void _sync() {
    final scheduler = context.read<ReminderScheduler?>();
    if (scheduler == null) return;
    final settings = context.read<ReminderCubit>().state;
    final l10n = context.l10n;
    final config = (
      settings.enabled,
      settings.minuteOfDay,
      l10n.reminderTitle,
      l10n.reminderBody,
    );
    if (config != _lastConfig) {
      _lastConfig = config;
      scheduler.configure(
        enabled: settings.enabled,
        minuteOfDay: settings.minuteOfDay,
        title: l10n.reminderTitle,
        body: l10n.reminderBody,
      );
    }
    final budget = context.read<BudgetCubit>().state;
    if (budget.status == BudgetStatus.loading) return;
    final today = budget.todayDate;
    final logged = ReminderRule.loggedOn(
      budget.record?.events ?? const [],
      today,
    );
    final key = (today, logged);
    if (key != _lastLogged) {
      _lastLogged = key;
      scheduler.setLogged(today, logged);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilt on every change of either cubit or the language; the child
    // is the same widget, so nothing below rebuilds because of it.
    context.watch<ReminderCubit>();
    context.watch<BudgetCubit>();
    Localizations.localeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
    return widget.child;
  }
}
