import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spend_arc/core/utils/constants.dart';
import 'package:spend_arc/features/dashboard/domain/entities/spending_summary.dart';
import 'package:spend_arc/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:spend_arc/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:spend_arc/features/transactions/domain/entities/transaction_entity.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_state.dart';


class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final TransactionBloc transactionBloc;
  late final StreamSubscription<TransactionState> _transactionSubscription;

  DashboardBloc({required this.transactionBloc}) : super(DashboardInitial()) {
    on<LoadDashboard>(_onLoadDashboard);
    on<TransactionsUpdated>(_onTransactionsUpdated);
    _transactionSubscription = transactionBloc.stream.listen((state) {
      if (state is TransactionLoaded) {
        add(TransactionsUpdated());
      }
    });
  }

  void _onLoadDashboard(
    LoadDashboard event,
    Emitter<DashboardState> emit,
  ) {
    emit(DashboardLoading());
    final txState = transactionBloc.state;
    if (txState is TransactionLoaded) {
      emit(DashboardLoaded(_buildSummary(txState.transactions)));
    } else {
      emit(const DashboardLoaded(SpendingSummary(
        totalExpenses: 0,
        totalIncome: 0,
        budget: AppConstants.monthlyBudget,
        categoryBreakdown: {},
        dailySpending: [],
      )));
    }
  }

  void _onTransactionsUpdated(
    TransactionsUpdated event,
    Emitter<DashboardState> emit,
  ) {
    final txState = transactionBloc.state;
    if (txState is TransactionLoaded) {
      emit(DashboardLoaded(_buildSummary(txState.transactions)));
    }
  }

  SpendingSummary _buildSummary(List<TransactionEntity> transactions) {
    double totalExpenses = 0;
    double totalIncome = 0;
    final categoryBreakdown = <String, double>{};
    final dailyMap = <String, double>{};

    final now = DateTime.now();
    // Initialize last 7 days
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final key = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      dailyMap[key] = 0;
    }

    for (final t in transactions) {
      if (t.type == TransactionType.expense) {
        totalExpenses += t.amount;
        categoryBreakdown[t.category] =
            (categoryBreakdown[t.category] ?? 0) + t.amount;

        final key = '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}-${t.date.day.toString().padLeft(2, '0')}';
        if (dailyMap.containsKey(key)) {
          dailyMap[key] = (dailyMap[key] ?? 0) + t.amount;
        }
      } else {
        totalIncome += t.amount;
      }
    }

    final dailySpending = dailyMap.entries.map((e) {
      return DailySpending(date: DateTime.parse(e.key), amount: e.value);
    }).toList();

    return SpendingSummary(
      totalExpenses: totalExpenses,
      totalIncome: totalIncome,
      budget: AppConstants.monthlyBudget,
      categoryBreakdown: categoryBreakdown,
      dailySpending: dailySpending,
    );
  }

  @override
  Future<void> close() {
    _transactionSubscription.cancel();
    return super.close();
  }
}
