import 'dart:math';
import 'package:spend_arc/core/error/exceptions.dart';
import 'package:spend_arc/features/transactions/data/models/transaction_model.dart';


abstract class TransactionRemoteDataSource {
  Future<List<TransactionModel>> getTransactions();
  Future<TransactionModel> addTransaction(TransactionModel transaction);
  Future<TransactionModel> updateTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(String id);
}

class TransactionRemoteDataSourceImpl implements TransactionRemoteDataSource {
  // Simulated remote storage
  final Map<String, TransactionModel> _remoteStore = {};
  final _random = Random();

  /// Simulates network delay (300-800ms)
  Future<void> _simulateDelay() async {
    await Future.delayed(Duration(milliseconds: 300 + _random.nextInt(500)));
  }

  /// Simulates occasional server failures (~10% chance)
  void _maybeThrow() {
    if (_random.nextDouble() < 0.1) {
      throw const ServerException(message: 'Simulated server error');
    }
  }

  @override
  Future<List<TransactionModel>> getTransactions() async {
    await _simulateDelay();
    _maybeThrow();
    final list = _remoteStore.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<TransactionModel> addTransaction(TransactionModel transaction) async {
    await _simulateDelay();
    _maybeThrow();
    final synced = TransactionModel(
      id: transaction.id,
      title: transaction.title,
      amount: transaction.amount,
      category: transaction.category,
      date: transaction.date,
      type: transaction.type,
      isSynced: true,
    );
    _remoteStore[synced.id] = synced;
    return synced;
  }

  @override
  Future<TransactionModel> updateTransaction(TransactionModel transaction) async {
    await _simulateDelay();
    _maybeThrow();
    final synced = TransactionModel(
      id: transaction.id,
      title: transaction.title,
      amount: transaction.amount,
      category: transaction.category,
      date: transaction.date,
      type: transaction.type,
      isSynced: true,
    );
    _remoteStore[synced.id] = synced;
    return synced;
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await _simulateDelay();
    _maybeThrow();
    _remoteStore.remove(id);
  }
}
