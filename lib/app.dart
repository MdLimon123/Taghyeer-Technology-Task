import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spend_arc/core/di/injection_container.dart';
import 'package:spend_arc/core/theme/app_theme.dart';
import 'package:spend_arc/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:spend_arc/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:spend_arc/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:spend_arc/features/transactions/presentation/pages/transactions_page.dart';

class SpendArcApp extends StatelessWidget {
  const SpendArcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpendArc',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const _AppShell(),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _currentIndex = 0;
  late final TransactionBloc _transactionBloc;
  late final DashboardBloc _dashboardBloc;

  @override
  void initState() {
    super.initState();
    _transactionBloc = sl<TransactionBloc>();
    _dashboardBloc = DashboardBloc(transactionBloc: _transactionBloc);

    // Load initial data
    _transactionBloc.add(LoadTransactions());
    _dashboardBloc.add(LoadDashboard());
  }

  @override
  void dispose() {
    _dashboardBloc.close();
    _transactionBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _transactionBloc),
        BlocProvider.value(value: _dashboardBloc),
      ],
      child: Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: _currentIndex,
            children: const [
              DashboardPage(),
              TransactionsPage(),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_rounded),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_rounded),
                label: 'Transactions',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
