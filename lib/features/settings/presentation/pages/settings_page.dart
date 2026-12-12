import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/backup/backup_service.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../budget/presentation/cubit/budget_cubit.dart';
import '../../../budget/presentation/pages/categories_page.dart';
import '../../../budget/presentation/cubit/category_cubit.dart';
import '../cubit/locale_cubit.dart';
import '../cubit/reminder_cubit.dart';
import '../cubit/theme_cubit.dart';

/// App preferences. Opened from the gear icon in the app bar.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const SettingsPage());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final mode = context.watch<ThemeCubit>().state;
    final locale = context.watch<LocaleCubit>().state;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.appearance, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            SegmentedButton<ThemeMode>(
              key: const Key('themeModeSelector'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto),
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode),
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode),
                  label: Text(l10n.themeDark),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (s) =>
                  context.read<ThemeCubit>().setMode(s.first),
            ),
            const SizedBox(height: 24),
            Text(l10n.language, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              key: const Key('languageSelector'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 'ar', label: Text(l10n.languageArabic)),
                ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (s) =>
                  context.read<LocaleCubit>().setLocale(Locale(s.first)),
            ),
            const SizedBox(height: 16),
            ListTile(
              key: const Key('openCategories'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.label_outline),
              title: Text(l10n.categoriesAndReminders),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(CategoriesPage.route()),
            ),
            if (context.read<ReminderCubit>().available)
              const _ReminderSection(),
            if (context.read<BackupService?>() case final backup?)
              _BackupSection(backup),
          ],
        ),
      ),
    );
  }
}

class _ReminderSection extends StatelessWidget {
  const _ReminderSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = context.watch<ReminderCubit>().state;
    final cubit = context.read<ReminderCubit>();
    final time = TimeOfDay(
      hour: settings.minuteOfDay ~/ 60,
      minute: settings.minuteOfDay % 60,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            key: const Key('reminderSwitch'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.reminder, style: theme.textTheme.titleMedium),
            subtitle: Text(
              settings.permissionDenied
                  ? l10n.reminderDenied
                  : l10n.reminderHelp,
              style: settings.permissionDenied
                  ? TextStyle(color: theme.colorScheme.error)
                  : null,
            ),
            value: settings.enabled,
            onChanged: cubit.setEnabled,
          ),
          ListTile(
            key: const Key('reminderTime'),
            contentPadding: EdgeInsets.zero,
            enabled: settings.enabled,
            leading: const Icon(Icons.schedule),
            title: Text(l10n.reminderTime),
            trailing: Text(
              time.format(context),
              key: const Key('reminderTimeValue'),
            ),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: time,
              );
              if (picked != null) {
                await cubit.setMinuteOfDay(picked.hour * 60 + picked.minute);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _BackupSection extends StatefulWidget {
  const _BackupSection(this.backup);

  final BackupService backup;

  @override
  State<_BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends State<_BackupSection> {
  bool _busy = false;

  void _show(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _export() async {
    setState(() => _busy = true);
    final l10n = context.l10n;
    try {
      final text = await widget.backup.export();
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) _show(l10n.backupCopied);
    } catch (_) {
      if (mounted) _show(l10n.backupFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final l10n = context.l10n;
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (!mounted) return;
    if (text == null || text.trim().isEmpty) {
      _show(l10n.backupEmptyClipboard);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupRestoreTitle),
        content: Text(l10n.backupRestoreBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            key: const Key('backupRestoreConfirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.backupRestoreConfirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final budget = context.read<BudgetCubit>();
    final categories = context.read<CategoryCubit>();
    final theme = context.read<ThemeCubit>();
    final locale = context.read<LocaleCubit>();
    try {
      await widget.backup.restore(text);
      budget.start();
      await categories.load();
      await theme.reload();
      await locale.reload();
      if (mounted) _show(context.l10n.backupRestored);
    } on BackupFormatException catch (e) {
      if (!mounted) return;
      _show(switch (e.reason) {
        BackupProblem.notBackup => l10n.backupNotBackup,
        BackupProblem.newerVersion => l10n.backupNewer,
        BackupProblem.invalidData => l10n.backupInvalid,
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.backup, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(l10n.backupHint, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('backupExport'),
            onPressed: _busy ? null : _export,
            icon: const Icon(Icons.copy_all_outlined),
            label: Text(l10n.backupExport),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('backupRestore'),
            onPressed: _busy ? null : _restore,
            icon: const Icon(Icons.restore),
            label: Text(l10n.backupRestore),
          ),
        ],
      ),
    );
  }
}

/// Gear button that opens [SettingsPage]; drop it into any app bar.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('openSettings'),
      tooltip: context.l10n.settings,
      onPressed: () => Navigator.of(context).push(SettingsPage.route()),
      icon: const Icon(Icons.settings_outlined),
    );
  }
}
