import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spend_arc/core/theme/app_theme.dart';
import 'package:spend_arc/features/dashboard/presentation/widgets/particle_burst_widget.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_state.dart';
import 'package:spend_arc/features/transactions/presentation/widgets/add_transaction_sheet.dart';
import 'package:spend_arc/features/transactions/presentation/widgets/transaction_tile.dart';

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionLoaded && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppTheme.accentColor.withOpacity(0.9),
            ),
          );
        }
      },
      builder: (context, state) {
        return Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Transactions',
                            style: Theme.of(context).textTheme.displayLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getSubtitle(state),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      // Add button
                      GestureDetector(
                        onTap: () => _showAddSheet(context),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryColor.withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Balance card
                if (state is TransactionLoaded) _buildBalanceCard(state),

                const SizedBox(height: 20),

                // Transaction list
                Expanded(child: _buildList(state, context)),
              ],
            ),
          ],
        );
      },
    );
  }

  String _getSubtitle(TransactionState state) {
    if (state is TransactionLoaded) {
      return '${state.transactions.length} transactions';
    }
    return 'Loading...';
  }

  Widget _buildBalanceCard(TransactionLoaded state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Current Balance',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '৳${state.balance.toStringAsFixed(0)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(TransactionState state, BuildContext context) {
    if (state is TransactionLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }

    if (state is TransactionError) {
      return Center(
        child: Text(
          state.message,
          style: const TextStyle(color: AppTheme.accentColor),
        ),
      );
    }

    if (state is TransactionLoaded) {
      if (state.transactions.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 64,
                color: AppTheme.textSecondary.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              const Text(
                'No transactions yet',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap + to add your first transaction',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: state.transactions.length,
        itemBuilder: (context, index) {
          final transaction = state.transactions[index];
          return TransactionTile(
            key: ValueKey(transaction.id),
            transaction: transaction,
            onDelete: () {
              // Trigger particle burst
              final box = context.findRenderObject() as RenderBox?;
              if (box != null) {
                final position = box.localToGlobal(
                  Offset(box.size.width / 2, box.size.height / 2),
                );
                ParticleBurstOverlay.show(context, position);
              }

              context.read<TransactionBloc>().add(
                    DeleteTransactionEvent(transaction.id),
                  );
            },
          );
        },
      );
    }

    return const SizedBox.shrink();
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(
        onAdd: (transaction) {
          context.read<TransactionBloc>().add(
                AddTransactionEvent(transaction),
              );
        },
      ),
    );
  }
}
