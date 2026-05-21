import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spend_arc/core/theme/app_theme.dart';
import 'package:spend_arc/features/dashboard/domain/entities/spending_summary.dart';
import 'package:spend_arc/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:spend_arc/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:spend_arc/features/dashboard/presentation/widgets/arc_meter_widget.dart';
import 'package:spend_arc/features/dashboard/presentation/widgets/spending_line_chart.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryColor),
          );
        }

        if (state is DashboardLoaded) {
          return _buildContent(context, state.summary);
        }

        return const Center(
          child: Text('No data', style: TextStyle(color: AppTheme.textSecondary)),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, SpendingSummary summary) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          // Greeting
          Text(
            'Dashboard',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Your financial overview',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 32),

          // Budget Arc Meter
          Center(
            child: ArcMeterWidget(
              percent: summary.budgetUsedPercent,
              totalSpent: summary.totalExpenses,
              budget: summary.budget,
            ),
          ),
          const SizedBox(height: 32),

          // Summary Cards
          Row(
            children: [
              _buildSummaryCard(
                'Income',
                '৳${summary.totalIncome.toStringAsFixed(0)}',
                AppTheme.successColor,
                Icons.arrow_downward_rounded,
              ),
              const SizedBox(width: 12),
              _buildSummaryCard(
                'Expenses',
                '৳${summary.totalExpenses.toStringAsFixed(0)}',
                AppTheme.accentColor,
                Icons.arrow_upward_rounded,
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Spending Trend
          const Text(
            'Spending Trend',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Last 7 days',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.bgCardLight),
            ),
            child: SpendingLineChart(data: summary.dailySpending),
          ),
          const SizedBox(height: 28),

          // Category Breakdown
          if (summary.categoryBreakdown.isNotEmpty) ...[
            const Text(
              'By Category',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ...summary.categoryBreakdown.entries.map(
              (e) => _buildCategoryBar(e.key, e.value, summary.totalExpenses),
            ),
          ],
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String label, String value, Color color, IconData icon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.bgCardLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBar(String category, double amount, double total) {
    final percent = total > 0 ? amount / total : 0.0;
    final colors = {
      'Food': const Color(0xFFFF6584),
      'Transport': const Color(0xFF6C63FF),
      'Shopping': const Color(0xFFFFAB40),
      'Entertainment': const Color(0xFF00D2FF),
      'Bills': const Color(0xFFE040FB),
      'Health': const Color(0xFF00E676),
      'Education': const Color(0xFF40C4FF),
      'Other': const Color(0xFF8D8E98),
    };
    final color = colors[category] ?? AppTheme.textSecondary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                category,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14,
                ),
              ),
              Text(
                '৳${amount.toStringAsFixed(0)}',
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: AppTheme.bgCardLight,
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
