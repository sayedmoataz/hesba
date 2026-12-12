import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/reminder/reminder_scheduler.dart';
import '../../../budget/domain/category.dart';
import '../../../budget/domain/reminder_rule.dart';
import '../../../budget/presentation/cubit/budget_cubit.dart';
import '../../../budget/presentation/cubit/category_cubit.dart';
import '../../../budget/presentation/widgets/category_name.dart';
import '../cubit/reminder_cubit.dart';

/// Keeps the device's reminders in step with the app: the end-of-day
/// switch, time and language, the category reminders, and what today has
/// logged (so deleting today's only expense brings today's reminder back).
class ReminderSync extends StatefulWidget {
  const ReminderSync({super.key, required this.child});

  final Widget child;

  @override
  State<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends State<ReminderSync> {
  Object? _lastConfig;
  Object? _lastLogged;
  List<CategoryAlarm>? _lastAlarms;
  Object? _lastCategories;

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
    final categories = context.read<CategoryCubit>().state;
    if (categories.loaded) {
      final alarms = [
        for (final r in categories.reminders)
          if (categories.byId(r.categoryId) case final c?)
            CategoryAlarm(
              id: r.id,
              categoryId: r.categoryId,
              minuteOfDay: r.minuteOfDay,
              weekdays: r.weekdays,
              title: l10n.categoryReminderTitle(categoryName(l10n, c)),
              body: l10n.categoryReminderBody,
            ),
      ];
      if (!_sameAlarms(alarms, _lastAlarms)) {
        _lastAlarms = alarms;
        scheduler.configureCategories(alarms);
      }
    }
    final budget = context.read<BudgetCubit>().state;
    if (budget.status == BudgetStatus.loading) return;
    final today = budget.todayDate;
    final events = budget.record?.events ?? const [];
    final logged = ReminderRule.loggedOn(events, today);
    final key = (today, logged);
    if (key != _lastLogged) {
      _lastLogged = key;
      scheduler.setLogged(today, logged);
    }
    final ids = CategoryRule.loggedOn(events, today).toList()..sort();
    final categoriesKey = (today, ids.join(','));
    if (categoriesKey != _lastCategories) {
      _lastCategories = categoriesKey;
      scheduler.setLoggedCategories(today, ids.toSet());
    }
  }

  static bool _sameAlarms(List<CategoryAlarm> a, List<CategoryAlarm>? b) {
    if (b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilt on every change of these cubits or the language; the child
    // is the same widget, so nothing below rebuilds because of it.
    context.watch<ReminderCubit>();
    context.watch<CategoryCubit>();
    context.watch<BudgetCubit>();
    Localizations.localeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
    return widget.child;
  }
}
