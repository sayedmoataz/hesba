import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/settings/settings_store.dart';
import 'core/theme/app_theme.dart';
import 'features/allowance/domain/expense_repository.dart';
import 'features/cycle/domain/cycle_repository.dart';
import 'features/cycle/presentation/cubit/cycle_setup_cubit.dart';
import 'features/cycle/presentation/pages/cycle_flow_page.dart';
import 'features/settings/presentation/cubit/theme_cubit.dart';

class HesbaApp extends StatelessWidget {
  const HesbaApp({
    super.key,
    required this.cycleRepository,
    required this.expenseRepository,
    this.settingsStore,
  });

  final CycleRepository cycleRepository;
  final ExpenseRepository expenseRepository;

  /// Saved preferences. Defaults to in-memory (nothing persists).
  final SettingsStore? settingsStore;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: cycleRepository),
        RepositoryProvider.value(value: expenseRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CycleSetupCubit(cycleRepository)..load()),
          BlocProvider(
            create: (_) =>
                ThemeCubit(settingsStore ?? InMemorySettingsStore())..load(),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) => MaterialApp(
            title: 'Hesba',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            home: const CycleFlowPage(),
          ),
        ),
      ),
    );
  }
}
