import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/l10n.dart';
import 'core/settings/settings_store.dart';
import 'core/theme/app_theme.dart';
import 'features/allowance/domain/expense_repository.dart';
import 'features/cycle/domain/cycle_repository.dart';
import 'features/cycle/presentation/cubit/cycle_setup_cubit.dart';
import 'features/cycle/presentation/pages/cycle_flow_page.dart';
import 'features/settings/presentation/cubit/locale_cubit.dart';
import 'features/settings/presentation/cubit/theme_cubit.dart';

class HesbaApp extends StatelessWidget {
  const HesbaApp({
    super.key,
    required this.cycleRepository,
    required this.expenseRepository,
    this.settingsStore,
    this.locale = LocaleCubit.defaultLocale,
  });

  final CycleRepository cycleRepository;
  final ExpenseRepository expenseRepository;

  /// Saved preferences. Defaults to in-memory (nothing persists).
  final SettingsStore? settingsStore;

  /// UI language on launch: the saved choice, read before the first frame.
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    final store = settingsStore ?? InMemorySettingsStore();
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: cycleRepository),
        RepositoryProvider.value(value: expenseRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CycleSetupCubit(cycleRepository)..load()),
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
              home: const CycleFlowPage(),
            );
          },
        ),
      ),
    );
  }
}
