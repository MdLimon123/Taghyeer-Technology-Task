import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spend_arc/core/usecases/usecase.dart';
import 'package:spend_arc/features/transactions/domain/usecases/add_transaction.dart';
import 'package:spend_arc/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:spend_arc/features/transactions/domain/usecases/get_transactions.dart';
import 'package:spend_arc/features/transactions/domain/usecases/update_transaction.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final GetTransactions getTransactions;
  final AddTransaction addTransaction;
  final UpdateTransaction updateTransaction;
  final DeleteTransaction deleteTransaction;

  TransactionBloc({
    required this.getTransactions,
    required this.addTransaction,
    required this.updateTransaction,
    required this.deleteTransaction,
  }) : super(TransactionInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<AddTransactionEvent>(_onAddTransaction);
    on<UpdateTransactionEvent>(_onUpdateTransaction);
    on<DeleteTransactionEvent>(_onDeleteTransaction);
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(TransactionLoading());
    final result = await getTransactions(NoParams());
    result.fold(
      (failure) => emit(TransactionError(failure.message)),
      (transactions) => emit(TransactionLoaded(transactions: transactions)),
    );
  }

  /// Optimistic update: immediately show the new transaction,
  /// then try to sync. Rollback on failure.
  Future<void> _onAddTransaction(
    AddTransactionEvent event,
    Emitter<TransactionState> emit,
  ) async {
    final currentState = state;
    if (currentState is TransactionLoaded) {
      // Optimistic: add immediately
      final optimisticList = [event.transaction, ...currentState.transactions];
      emit(TransactionLoaded(transactions: optimisticList));

      // Try to persist
      final result = await addTransaction(event.transaction);
      result.fold(
        (failure) {
          // Rollback to previous state
          emit(currentState.copyWith(
            errorMessage: 'Failed to add: ${failure.message}. Rolled back.',
          ));
        },
        (synced) {
          // Update with synced version
          final updated = optimisticList.map((t) {
            return t.id == synced.id ? synced : t;
          }).toList();
          emit(TransactionLoaded(transactions: updated));
        },
      );
    }
  }

  Future<void> _onUpdateTransaction(
    UpdateTransactionEvent event,
    Emitter<TransactionState> emit,
  ) async {
    final currentState = state;
    if (currentState is TransactionLoaded) {
      // Optimistic update
      final optimisticList = currentState.transactions.map((t) {
        return t.id == event.transaction.id ? event.transaction : t;
      }).toList();
      emit(TransactionLoaded(transactions: optimisticList));

      final result = await updateTransaction(event.transaction);
      result.fold(
        (failure) {
          // Rollback
          emit(currentState.copyWith(
            errorMessage: 'Failed to update: ${failure.message}. Rolled back.',
          ));
        },
        (synced) {
          final updated = optimisticList.map((t) {
            return t.id == synced.id ? synced : t;
          }).toList();
          emit(TransactionLoaded(transactions: updated));
        },
      );
    }
  }

  /// Optimistic delete with rollback
  Future<void> _onDeleteTransaction(
    DeleteTransactionEvent event,
    Emitter<TransactionState> emit,
  ) async {
    final currentState = state;
    if (currentState is TransactionLoaded) {
      // Optimistic: remove immediately
      final optimisticList = currentState.transactions
          .where((t) => t.id != event.transactionId)
          .toList();
      emit(TransactionLoaded(transactions: optimisticList));

      final result = await deleteTransaction(event.transactionId);
      result.fold(
        (failure) {
          // Rollback — restore the deleted item
          emit(currentState.copyWith(
            errorMessage: 'Failed to delete: ${failure.message}. Rolled back.',
          ));
        },
        (_) {
          // Already showing correct state
        },
      );
    }
  }
}
