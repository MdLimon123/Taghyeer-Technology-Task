import 'package:equatable/equatable.dart';

class SpendingSummary extends Equatable {
  final double totalExpenses;
  final double totalIncome;
  final double budget;
  final Map<String, double> categoryBreakdown;
  final List<DailySpending> dailySpending;

  const SpendingSummary({
    required this.totalExpenses,
    required this.totalIncome,
    required this.budget,
    required this.categoryBreakdown,
    required this.dailySpending,
  });

  double get budgetUsedPercent =>
      budget > 0 ? (totalExpenses / budget).clamp(0.0, 1.5) : 0.0;

  double get balance => totalIncome - totalExpenses;

  @override
  List<Object?> get props => [
        totalExpenses,
        totalIncome,
        budget,
        categoryBreakdown,
        dailySpending,
      ];
}

class DailySpending extends Equatable {
  final DateTime date;
  final double amount;

  const DailySpending({required this.date, required this.amount});

  @override
  List<Object?> get props => [date, amount];
}
