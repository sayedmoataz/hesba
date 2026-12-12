import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/l10n.dart';

import 'features/allowance/domain/expense_repository.dart';
import 'features/cycle/domain/cycle_repository.dart';
import 'features/cycle/presentation/cubit/cycle_setup_cubit.dart';
import 'features/cycle/presentation/pages/cycle_flow_page.dart';

class HesbaApp extends StatelessWidget {
  const HesbaApp({
    super.key,
    required this.cycleRepository,
    required this.expenseRepository,
    this.locale = const Locale('ar'),
  });

  final CycleRepository cycleRepository;
  final ExpenseRepository expenseRepository;

  /// UI language. Arabic (RTL) unless the user picks English.
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: cycleRepository),
        RepositoryProvider.value(value: expenseRepository),
      ],
      child: BlocProvider(
        create: (_) => CycleSetupCubit(cycleRepository)..load(),
        child: MaterialApp(
          onGenerateTitle: (context) => context.l10n.appTitle,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          debugShowCheckedModeBanner: false,
          theme: ThemeData(colorSchemeSeed: const Color(0xFF2E7D5B)),
          home: const CycleFlowPage(),
        ),
      ),
    );
  }
}
