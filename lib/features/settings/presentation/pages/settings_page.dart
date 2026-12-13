import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/backup/backup_files.dart';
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

  BackupFiles? get _files => context.read<BackupFiles?>();

  void _show(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy() => _run(() async {
    final l10n = context.l10n;
    try {
      final text = await widget.backup.export();
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) _show(l10n.backupCopied);
    } catch (_) {
      if (mounted) _show(l10n.backupFailed);
    }
  });

  Future<void> _saveFile() => _run(() async {
    final l10n = context.l10n;
    try {
      final text = await widget.backup.export();
      final now = DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');
      final name =
          'hesba-backup-${now.year}-${two(now.month)}-${two(now.day)}.json';
      if (await _files!.save(name, text) && mounted) _show(l10n.backupSaved);
    } catch (_) {
      if (mounted) _show(l10n.backupFailed);
    }
  });

  Future<void> _restoreFile() => _run(() async {
    final String? text;
    try {
      text = await _files!.open();
    } catch (_) {
      if (mounted) _show(context.l10n.backupReadFailed);
      return;
    }
    if (text == null || !mounted) return; // Cancelled.
    await _restore(text, fromClipboard: false);
  });

  Future<void> _restoreClipboard() => _run(() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (!mounted) return;
    if (text == null || text.trim().isEmpty) {
      _show(context.l10n.backupEmptyClipboard);
      return;
    }
    await _restore(text, fromClipboard: true);
  });

  void _showProblem(BackupProblem problem) {
    final l10n = context.l10n;
    _show(switch (problem) {
      BackupProblem.notBackup => l10n.backupNotBackup,
      BackupProblem.newerVersion => l10n.backupNewer,
      BackupProblem.invalidData => l10n.backupInvalid,
    });
  }

  /// Checks [text], asks before replacing everything, then restores it.
  Future<void> _restore(String text, {required bool fromClipboard}) async {
    final l10n = context.l10n;
    final BackupInfo info;
    try {
      info = widget.backup.inspect(text);
    } on BackupFormatException catch (e) {
      _showProblem(e.reason);
      return;
    }
    final at = info.exportedAt?.toLocal();
    final date = at == null
        ? null
        : '${context.date(at)}, '
              '${TimeOfDay.fromDateTime(at).format(context)}';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupRestoreTitle),
        content: Text(
          date == null
              ? l10n.backupRestoreBodyUndated
              : l10n.backupRestoreBodyDated(date),
          key: const Key('backupRestoreBody'),
        ),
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
    final budget = context.read<BudgetCubit>();
    final categories = context.read<CategoryCubit>();
    final theme = context.read<ThemeCubit>();
    final locale = context.read<LocaleCubit>();
    try {
      await widget.backup.restore(text);
      // Don't leave the whole history in the keyboard's clipboard.
      if (fromClipboard) await Clipboard.setData(const ClipboardData(text: ''));
      budget.start();
      await categories.load();
      await theme.reload();
      await locale.reload();
      if (mounted) _show(context.l10n.backupRestored);
    } on BackupFormatException catch (e) {
      if (mounted) _showProblem(e.reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final files = _files != null;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.backup, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            files ? l10n.backupFileHint : l10n.backupHint,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          if (files) ...[
            FilledButton.tonalIcon(
              key: const Key('backupSaveFile'),
              onPressed: _busy ? null : _saveFile,
              icon: const Icon(Icons.save_alt),
              label: Text(l10n.backupSaveFile),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              key: const Key('backupOpenFile'),
              onPressed: _busy ? null : _restoreFile,
              icon: const Icon(Icons.file_open_outlined),
              label: Text(l10n.backupOpenFile),
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton.icon(
            key: const Key('backupExport'),
            onPressed: _busy ? null : _copy,
            icon: const Icon(Icons.copy_all_outlined),
            label: Text(files ? l10n.backupCopy : l10n.backupExport),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('backupRestore'),
            onPressed: _busy ? null : _restoreClipboard,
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
