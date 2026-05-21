import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spend_arc/core/error/exceptions.dart';
import 'package:spend_arc/core/error/failures.dart';
import 'package:spend_arc/features/transactions/data/models/transaction_model.dart';
import 'package:spend_arc/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:spend_arc/features/transactions/domain/entities/transaction_entity.dart';

import '../../../../helpers/test_helpers.dart';

void main() {
  late TransactionRepositoryImpl repository;
  late MockTransactionLocalDataSource mockLocalDataSource;
  late MockTransactionRemoteDataSource mockRemoteDataSource;
  late MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockLocalDataSource = MockTransactionLocalDataSource();
    mockRemoteDataSource = MockTransactionRemoteDataSource();
    mockNetworkInfo = MockNetworkInfo();
    repository = TransactionRepositoryImpl(
      localDataSource: mockLocalDataSource,
      remoteDataSource: mockRemoteDataSource,
      networkInfo: mockNetworkInfo,
    );
  });

  setUpAll(() {
    registerFallbackValue(TransactionModel.fromEntity(tTransaction));
  });

  group('getTransactions', () {
    final tModels = tTransactionList
        .map((e) => TransactionModel.fromEntity(e))
        .toList();

    // Unit Test 1: Repository returns Right on success
    test('should return local transactions on success', () async {
      // arrange
      when(() => mockLocalDataSource.getTransactions())
          .thenAnswer((_) async => tModels);
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);

      // act
      final result = await repository.getTransactions();

      // assert
      expect(result, isA<Right>());
      result.fold(
        (failure) => fail('Should not return failure'),
        (transactions) {
          expect(transactions.length, 2);
          expect(transactions[0].id, tTransaction.id);
        },
      );
      verify(() => mockLocalDataSource.getTransactions()).called(1);
    });

    // Unit Test (part of test 1): Returns Left on cache failure
    test('should return CacheFailure when local datasource throws', () async {
      // arrange
      when(() => mockLocalDataSource.getTransactions())
          .thenThrow(const CacheException());

      // act
      final result = await repository.getTransactions();

      // assert
      expect(result, isA<Left>());
      result.fold(
        (failure) => expect(failure, isA<CacheFailure>()),
        (_) => fail('Should not return success'),
      );
    });
  });
}
