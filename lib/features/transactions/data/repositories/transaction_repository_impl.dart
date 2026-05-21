import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:spend_arc/core/error/exceptions.dart';
import 'package:spend_arc/core/error/failures.dart';
import 'package:spend_arc/core/network/network_info.dart';
import 'package:spend_arc/features/transactions/data/datasources/transaction_local_datasource.dart';
import 'package:spend_arc/features/transactions/data/datasources/transaction_remote_datasource.dart';
import 'package:spend_arc/features/transactions/data/models/transaction_model.dart';
import 'package:spend_arc/features/transactions/domain/entities/transaction_entity.dart';
import 'package:spend_arc/features/transactions/domain/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;
  final TransactionRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  TransactionRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
  });

  /// Offline-first: always load from local first, then sync in background.
  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactions() async {
    try {
      // Always load from local cache first (instant)
      final localTransactions = await localDataSource.getTransactions();

      // Try background sync if online
      if (await networkInfo.isConnected) {
        _backgroundSync();
      }

      return Right(localTransactions);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, TransactionEntity>> addTransaction(
    TransactionEntity transaction,
  ) async {
    final model = TransactionModel.fromEntity(transaction);

    try {
      // Always save locally first
      await localDataSource.cacheTransaction(model);

      if (await networkInfo.isConnected) {
        try {
          final synced = await remoteDataSource.addTransaction(model);
          await localDataSource.cacheTransaction(synced);
          return Right(synced);
        } on ServerException {
          // Queue for later sync
          await localDataSource.addToWriteQueue({
            'operation': 'add',
            'data': model.toJson(),
          });
          return Right(model);
        }
      } else {
        // Offline — queue the write
        await localDataSource.addToWriteQueue({
          'operation': 'add',
          'data': model.toJson(),
        });
        return Right(model);
      }
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, TransactionEntity>> updateTransaction(
    TransactionEntity transaction,
  ) async {
    final model = TransactionModel.fromEntity(transaction);

    try {
      await localDataSource.cacheTransaction(model);

      if (await networkInfo.isConnected) {
        try {
          final synced = await remoteDataSource.updateTransaction(model);
          await localDataSource.cacheTransaction(synced);
          return Right(synced);
        } on ServerException {
          await localDataSource.addToWriteQueue({
            'operation': 'update',
            'data': model.toJson(),
          });
          return Right(model);
        }
      } else {
        await localDataSource.addToWriteQueue({
          'operation': 'update',
          'data': model.toJson(),
        });
        return Right(model);
      }
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(String id) async {
    try {
      await localDataSource.deleteTransaction(id);

      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.deleteTransaction(id);
        } on ServerException {
          await localDataSource.addToWriteQueue({
            'operation': 'delete',
            'data': {'id': id},
          });
        }
      } else {
        await localDataSource.addToWriteQueue({
          'operation': 'delete',
          'data': {'id': id},
        });
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> syncTransactions() async {
    try {
      if (!await networkInfo.isConnected) {
        return const Left(NetworkFailure());
      }

      // Process write queue
      final queue = await localDataSource.getWriteQueue();
      for (final op in queue) {
        final operation = op['operation'] as String;
        final data = op['data'] as Map<String, dynamic>;

        try {
          switch (operation) {
            case 'add':
              await remoteDataSource
                  .addTransaction(TransactionModel.fromJson(data));
              break;
            case 'update':
              await remoteDataSource
                  .updateTransaction(TransactionModel.fromJson(data));
              break;
            case 'delete':
              await remoteDataSource.deleteTransaction(data['id'] as String);
              break;
          }
        } on ServerException {
          // Skip failed ops, they'll remain in queue
          continue;
        }
      }
      await localDataSource.clearWriteQueue();

      // Fetch remote and diff with local using isolate
      final remoteTransactions = await remoteDataSource.getTransactions();
      final localTransactions = await localDataSource.getTransactions();

      final merged = await compute(_diffAndMerge, {
        'remote': remoteTransactions.map((t) => t.toJson()).toList(),
        'local': localTransactions.map(
          (t) => TransactionModel.fromEntity(t).toJson(),
        ).toList(),
      });

      final mergedModels =
          merged.map((json) => TransactionModel.fromJson(json)).toList();
      await localDataSource.cacheTransactions(mergedModels);

      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  /// Background sync — fire and forget
  void _backgroundSync() {
    syncTransactions();
  }

  /// Runs in a separate isolate for heavy diff computation
  static List<Map<String, dynamic>> _diffAndMerge(
    Map<String, dynamic> params,
  ) {
    final remote =
        (params['remote'] as List).cast<Map<String, dynamic>>();
    final local =
        (params['local'] as List).cast<Map<String, dynamic>>();

    final merged = <String, Map<String, dynamic>>{};

    // Add all local (local-first priority for unsynced)
    for (final item in local) {
      merged[item['id'] as String] = item;
    }

    // Merge remote (synced items take priority)
    for (final item in remote) {
      final id = item['id'] as String;
      if (!merged.containsKey(id) || merged[id]!['isSynced'] == false) {
        merged[id] = item;
      }
    }

    return merged.values.toList();
  }
}
