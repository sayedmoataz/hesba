import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'features/allowance/domain/expense_repository.dart';
import 'features/cycle/domain/cycle_repository.dart';
import 'features/cycle/presentation/cubit/cycle_setup_cubit.dart';
import 'features/cycle/presentation/pages/cycle_flow_page.dart';

class HesbaApp extends StatelessWidget {
  const HesbaApp({
    super.key,
    required this.cycleRepository,
    required this.expenseRepository,
  });

  final CycleRepository cycleRepository;
  final ExpenseRepository expenseRepository;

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
          title: 'Hesba',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(colorSchemeSeed: const Color(0xFF2E7D5B)),
          home: const CycleFlowPage(),
        ),
      ),
    );
  }
}
