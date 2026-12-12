import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/backup/backup_service.dart';
import 'core/launch/launch_actions.dart';
import 'core/l10n/l10n.dart';
import 'core/settings/settings_store.dart';
import 'core/theme/app_theme.dart';
import 'features/budget/domain/budget_repository.dart';
import 'features/budget/presentation/cubit/budget_cubit.dart';
import 'features/budget/presentation/pages/budget_flow_page.dart';
import 'features/settings/presentation/cubit/locale_cubit.dart';
import 'features/settings/presentation/cubit/theme_cubit.dart';

class HesbaApp extends StatelessWidget {
  const HesbaApp({
    super.key,
    required this.budgetRepository,
    this.backupService,
    this.launchActions,
    this.clock,
    this.refreshAtMidnight = true,
    this.settingsStore,
    this.locale = LocaleCubit.defaultLocale,
  });

  final BudgetRepository budgetRepository;

  /// Backup export/restore in Settings; hidden when null.
  final BackupService? backupService;

  /// App shortcut launches ("Add expense"); none when null.
  final LaunchActions? launchActions;

  /// Defaults to the real clock; tests pass a fixed one.
  final DateTime Function()? clock;
  final bool refreshAtMidnight;

  /// Saved preferences. Defaults to in-memory (nothing persists).
  final SettingsStore? settingsStore;

  /// UI language on launch: the saved choice, read before the first frame.
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    final store = settingsStore ?? InMemorySettingsStore();
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<BudgetRepository>.value(value: budgetRepository),
        RepositoryProvider<BackupService?>.value(value: backupService),
        RepositoryProvider<LaunchActions?>.value(value: launchActions),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => BudgetCubit(
              budgetRepository,
              clock: clock,
              refreshAtMidnight: refreshAtMidnight,
            )..start(),
          ),
          BlocProvider(create: (_) => ThemeCubit(store)..load()),
          BlocProvider(create: (_) => LocaleCubit(store, initial: locale)),
        ],
        child: Builder(
          builder: (context) {
            final themeMode = context.watch<ThemeCubit>().state;
            final locale = context.watch<LocaleCubit>().state;
            return MaterialApp(
              onGenerateTitle: (context) => context.l10n.appTitle,
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              home: const BudgetFlowPage(),
            );
          },
        ),
      ),
    );
  }
}
