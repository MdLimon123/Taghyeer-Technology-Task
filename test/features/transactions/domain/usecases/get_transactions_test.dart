import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spend_arc/core/usecases/usecase.dart';
import 'package:spend_arc/features/transactions/domain/usecases/get_transactions.dart';

import '../../../../helpers/test_helpers.dart';

void main() {
  late GetTransactions usecase;
  late MockTransactionRepository mockRepository;

  setUp(() {
    mockRepository = MockTransactionRepository();
    usecase = GetTransactions(mockRepository);
  });

  // Unit Test 3: GetTransactions usecase returns transaction list
  test('should return list of transactions from the repository', () async {
    // arrange
    when(() => mockRepository.getTransactions())
        .thenAnswer((_) async => Right(tTransactionList));

    // act
    final result = await usecase(NoParams());

    // assert
    expect(result, Right(tTransactionList));
    expect(
      result.fold((l) => null, (r) => r.length),
      2,
    );
    verify(() => mockRepository.getTransactions()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}
