import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:spend_arc/core/error/exceptions.dart';
import 'package:spend_arc/features/transactions/data/models/transaction_model.dart';

abstract class TransactionLocalDataSource {
  Future<List<TransactionModel>> getTransactions();
  Future<void> cacheTransaction(TransactionModel transaction);
  Future<void> cacheTransactions(List<TransactionModel> transactions);
  Future<void> deleteTransaction(String id);
  Future<void> addToWriteQueue(Map<String, dynamic> operation);
  Future<List<Map<String, dynamic>>> getWriteQueue();
  Future<void> clearWriteQueue();
}

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final Box transactionsBox;
  final Box writeQueueBox;

  TransactionLocalDataSourceImpl({
    required this.transactionsBox,
    required this.writeQueueBox,
  });

  @override
  Future<List<TransactionModel>> getTransactions() async {
    try {
      final transactions = <TransactionModel>[];
      for (final key in transactionsBox.keys) {
        final jsonStr = transactionsBox.get(key) as String;
        final json = jsonDecode(jsonStr) as Map<String, dynamic>;
        transactions.add(TransactionModel.fromJson(json));
      }
      transactions.sort((a, b) => b.date.compareTo(a.date));
      return transactions;
    } catch (e) {
      throw const CacheException(message: 'Failed to load cached transactions');
    }
  }

  @override
  Future<void> cacheTransaction(TransactionModel transaction) async {
    try {
      await transactionsBox.put(
        transaction.id,
        jsonEncode(transaction.toJson()),
      );
    } catch (e) {
      throw const CacheException(message: 'Failed to cache transaction');
    }
  }

  @override
  Future<void> cacheTransactions(List<TransactionModel> transactions) async {
    try {
      final map = <String, String>{};
      for (final t in transactions) {
        map[t.id] = jsonEncode(t.toJson());
      }
      await transactionsBox.putAll(map);
    } catch (e) {
      throw const CacheException(message: 'Failed to cache transactions');
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    try {
      await transactionsBox.delete(id);
    } catch (e) {
      throw const CacheException(message: 'Failed to delete cached transaction');
    }
  }

  @override
  Future<void> addToWriteQueue(Map<String, dynamic> operation) async {
    try {
      await writeQueueBox.add(jsonEncode(operation));
    } catch (e) {
      throw const CacheException(message: 'Failed to add to write queue');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getWriteQueue() async {
    try {
      final queue = <Map<String, dynamic>>[];
      for (final value in writeQueueBox.values) {
        queue.add(jsonDecode(value as String) as Map<String, dynamic>);
      }
      return queue;
    } catch (e) {
      throw const CacheException(message: 'Failed to read write queue');
    }
  }

  @override
  Future<void> clearWriteQueue() async {
    try {
      await writeQueueBox.clear();
    } catch (e) {
      throw const CacheException(message: 'Failed to clear write queue');
    }
  }
}
