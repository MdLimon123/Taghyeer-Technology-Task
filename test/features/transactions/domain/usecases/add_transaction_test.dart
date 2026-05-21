import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spend_arc/features/transactions/domain/usecases/add_transaction.dart';

import '../../../../helpers/test_helpers.dart';

void main() {
  late AddTransaction usecase;
  late MockTransactionRepository mockRepository;

  setUp(() {
    mockRepository = MockTransactionRepository();
    usecase = AddTransaction(mockRepository);
  });

  setUpAll(() {
    registerFallbackValue(tTransaction);
  });

  // Unit Test 2: AddTransaction usecase calls repository correctly
  test('should call repository.addTransaction with the given entity', () async {
    // arrange
    when(() => mockRepository.addTransaction(any()))
        .thenAnswer((_) async => Right(tTransaction));

    // act
    final result = await usecase(tTransaction);

    // assert
    expect(result, Right(tTransaction));
    verify(() => mockRepository.addTransaction(tTransaction)).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}
