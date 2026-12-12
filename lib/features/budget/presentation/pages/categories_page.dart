import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/reminder/reminder_scheduler.dart';
import '../../../../core/widgets/money_field.dart';
import '../../domain/budget_repository.dart';
import '../../domain/category.dart';
import '../cubit/category_cubit.dart';
import '../widgets/category_name.dart';

/// Expense categories with their usual amounts, and the reminders to log
/// them (on devices that can show reminders).
class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const CategoriesPage());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final state = context.watch<CategoryCubit>().state;
    final scheduler = context.read<ReminderScheduler?>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesAndReminders)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.categories, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.categoriesHelp, style: theme.textTheme.bodySmall),
            if (state.offered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l10n.noCategories),
              ),
            for (final c in state.offered)
              ListTile(
                key: Key('categoryTile-${c.id}'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.label_outline),
                title: Text(categoryName(l10n, c)),
                subtitle: Text(
                  c.usualAmount == null
                      ? l10n.noUsualAmount
                      : l10n.usualAmount(context.money(c.usualAmount!)),
                ),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => _editCategory(context, c),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('addCategory'),
                onPressed: () => _editCategory(context, null),
                icon: const Icon(Icons.add),
                label: Text(l10n.addCategory),
              ),
            ),
            if (scheduler != null) ...[
              const Divider(height: 32),
              Text(l10n.categoryReminders, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                l10n.categoryRemindersHelp,
                style: theme.textTheme.bodySmall,
              ),
              for (final r in state.reminders)
                if (state.byId(r.categoryId) case final c?)
                  ListTile(
                    key: Key('reminderTile-${r.id}'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: Text(categoryName(l10n, c)),
                    subtitle: Text(
                      '${_time(r.minuteOfDay).format(context)} · '
                      '${weekdaysText(context, r.weekdays)}',
                    ),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => _editReminder(context, r),
                  ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('addReminder'),
                  onPressed: state.offered.isEmpty
                      ? null
                      : () => _editReminder(context, null),
                  icon: const Icon(Icons.add_alarm),
                  label: Text(l10n.addReminder),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static TimeOfDay _time(int minute) =>
      TimeOfDay(hour: minute ~/ 60, minute: minute % 60);

  Future<void> _editCategory(
    BuildContext context,
    ExpenseCategory? existing,
  ) async {
    final cubit = context.read<CategoryCubit>();
    await showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _CategoryDialog(existing: existing),
      ),
    );
  }

  Future<void> _editReminder(
    BuildContext context,
    CategoryReminder? existing,
  ) async {
    final cubit = context.read<CategoryCubit>();
    final scheduler = context.read<ReminderScheduler?>();
    final messenger = ScaffoldMessenger.of(context);
    final denied = context.l10n.reminderDenied;
    if (existing == null && scheduler != null) {
      if (!await scheduler.requestPermission()) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(denied)));
        return;
      }
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _ReminderDialog(existing: existing),
      ),
    );
  }
}

/// "Every day", or the picked days in the week's order, e.g. "Sun, Tue".
String weekdaysText(BuildContext context, int weekdays) {
  final l10n = context.l10n;
  if (weekdays == CategoryReminder.everyDay) return l10n.everyDay;
  return [
    for (final d in weekOrder(context))
      if (weekdays & (1 << d) != 0) weekdayName(l10n.localeName, d),
  ].join(context.l10n.localeName == 'ar' ? '، ' : ', ');
}

/// Monday is 0, Sunday 6, in the locale's week order.
List<int> weekOrder(BuildContext context) {
  // 0 is Sunday here.
  final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  final mondayFirst = (first + 6) % 7;
  return [for (var i = 0; i < 7; i++) (mondayFirst + i) % 7];
}

/// Short weekday name; [day] 0 is Monday.
String weekdayName(String locale, int day) =>
    DateFormat.E(locale).format(DateTime(2024, 1, 1 + day));

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({this.existing});

  final ExpenseCategory? existing;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final TextEditingController _name;
  late final TextEditingController _usual;
  String? _nameError;
  String? _usualError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    final usual = widget.existing?.usualAmount;
    _usual = TextEditingController(
      text: usual == null ? '' : Money.format(usual),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_name.text.isEmpty && widget.existing != null) {
      _name.text = categoryName(context.l10n, widget.existing!);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _usual.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _name.text.trim();
    final usualText = _usual.text.trim();
    final usual = usualText.isEmpty ? null : Money.tryParse(usualText);
    setState(() {
      _nameError = name.isEmpty || name.length > 40
          ? l10n.categoryNameError
          : null;
      _usualError = usualText.isNotEmpty && (usual == null || usual <= 0)
          ? l10n.expenseAmountError
          : null;
    });
    if (_nameError != null || _usualError != null) return;
    setState(() => _saving = true);
    final cubit = context.read<CategoryCubit>();
    final existing = widget.existing;
    final BudgetStorageError? error;
    if (existing == null) {
      error = await cubit.add(name: name, usualAmount: usual);
    } else {
      // A preset keeps following the app's language until renamed.
      final keepPreset =
          existing.preset != null &&
          existing.name == null &&
          name == categoryName(l10n, existing);
      error = await cubit.update(
        existing.id,
        name: keepPreset ? null : name,
        usualAmount: usual,
      );
    }
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _nameError = l10n.categoryNameError;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final existing = widget.existing!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteCategoryTitle(categoryName(l10n, existing))),
        content: Text(l10n.deleteCategoryBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('confirmDeleteCategory'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _saving = true);
    await context.read<CategoryCubit>().delete(existing.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        widget.existing == null ? l10n.addCategory : l10n.editCategory,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('categoryName'),
              controller: _name,
              autofocus: widget.existing == null,
              maxLength: 40,
              decoration: InputDecoration(
                labelText: l10n.categoryNameLabel,
                errorText: _nameError,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            KeyedSubtree(
              key: const Key('categoryUsual'),
              child: MoneyField(
                controller: _usual,
                label: l10n.usualAmountLabel,
                error: _usualError,
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.existing != null)
          TextButton(
            key: const Key('deleteCategory'),
            onPressed: _saving ? null : _delete,
            child: Text(l10n.delete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('saveCategory'),
          onPressed: _saving ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _ReminderDialog extends StatefulWidget {
  const _ReminderDialog({this.existing});

  final CategoryReminder? existing;

  @override
  State<_ReminderDialog> createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<_ReminderDialog> {
  late int? _categoryId = widget.existing?.categoryId;
  late int _minute = widget.existing?.minuteOfDay ?? 9 * 60;
  late int _weekdays = widget.existing?.weekdays ?? CategoryReminder.everyDay;
  bool _categoryMissing = false;
  bool _saving = false;

  Future<void> _save() async {
    final categoryId = _categoryId;
    setState(() => _categoryMissing = categoryId == null);
    if (categoryId == null || _weekdays == 0) return;
    setState(() => _saving = true);
    final cubit = context.read<CategoryCubit>();
    final existing = widget.existing;
    if (existing == null) {
      await cubit.addReminder(
        categoryId: categoryId,
        minuteOfDay: _minute,
        weekdays: _weekdays,
      );
    } else {
      await cubit.updateReminder(
        existing.id,
        categoryId: categoryId,
        minuteOfDay: _minute,
        weekdays: _weekdays,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    setState(() => _saving = true);
    await context.read<CategoryCubit>().deleteReminder(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final offered = context.watch<CategoryCubit>().state.offered;
    final time = TimeOfDay(hour: _minute ~/ 60, minute: _minute % 60);
    return AlertDialog(
      title: Text(
        widget.existing == null ? l10n.addReminder : l10n.editReminder,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int>(
              key: const Key('reminderCategory'),
              initialValue: offered.any((c) => c.id == _categoryId)
                  ? _categoryId
                  : null,
              decoration: InputDecoration(
                labelText: l10n.reminderCategory,
                errorText: _categoryMissing ? l10n.reminderCategoryError : null,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final c in offered)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(categoryName(l10n, c)),
                  ),
              ],
              onChanged: (v) => setState(() {
                _categoryId = v;
                _categoryMissing = false;
              }),
            ),
            const SizedBox(height: 8),
            ListTile(
              key: const Key('categoryReminderTime'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(l10n.reminderTime),
              trailing: Text(time.format(context)),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: time,
                );
                if (picked != null) {
                  setState(() => _minute = picked.hour * 60 + picked.minute);
                }
              },
            ),
            Text(l10n.reminderDays, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final d in weekOrder(context))
                  FilterChip(
                    key: Key('weekday-$d'),
                    label: Text(weekdayName(l10n.localeName, d)),
                    selected: _weekdays & (1 << d) != 0,
                    onSelected: (on) => setState(
                      () => _weekdays = on
                          ? _weekdays | (1 << d)
                          : _weekdays & ~(1 << d),
                    ),
                  ),
              ],
            ),
            if (_weekdays == 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.reminderDaysError,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        if (widget.existing != null)
          TextButton(
            key: const Key('deleteReminder'),
            onPressed: _saving ? null : _delete,
            child: Text(l10n.delete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('saveReminder'),
          onPressed: _saving || _weekdays == 0 ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
