import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spend_arc/core/error/failures.dart';
import 'package:spend_arc/core/usecases/usecase.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_state.dart';

import '../../../../helpers/test_helpers.dart';

void main() {
  late TransactionBloc bloc;
  late MockGetTransactions mockGetTransactions;
  late MockAddTransaction mockAddTransaction;
  late MockUpdateTransaction mockUpdateTransaction;
  late MockDeleteTransaction mockDeleteTransaction;

  setUp(() {
    mockGetTransactions = MockGetTransactions();
    mockAddTransaction = MockAddTransaction();
    mockUpdateTransaction = MockUpdateTransaction();
    mockDeleteTransaction = MockDeleteTransaction();
    bloc = TransactionBloc(
      getTransactions: mockGetTransactions,
      addTransaction: mockAddTransaction,
      updateTransaction: mockUpdateTransaction,
      deleteTransaction: mockDeleteTransaction,
    );
  });

  setUpAll(() {
    registerFallbackValue(NoParams());
    registerFallbackValue(tTransaction);
    registerFallbackValue('test-id');
  });

  tearDown(() {
    bloc.close();
  });

  test('initial state should be TransactionInitial', () {
    expect(bloc.state, TransactionInitial());
  });

  // Unit Test 4: BLoC emits correct states on LoadTransactions
  blocTest<TransactionBloc, TransactionState>(
    'emits [Loading, Loaded] when LoadTransactions succeeds',
    build: () {
      when(() => mockGetTransactions(any()))
          .thenAnswer((_) async => Right(tTransactionList));
      return bloc;
    },
    act: (bloc) => bloc.add(LoadTransactions()),
    expect: () => [
      TransactionLoading(),
      TransactionLoaded(transactions: tTransactionList),
    ],
  );

  // Unit Test 5: BLoC rollback on add failure
  blocTest<TransactionBloc, TransactionState>(
    'rolls back on AddTransaction failure (optimistic update rollback)',
    build: () {
      when(() => mockAddTransaction(any()))
          .thenAnswer((_) async => const Left(ServerFailure()));
      return bloc;
    },
    seed: () => TransactionLoaded(transactions: tTransactionList),
    act: (bloc) => bloc.add(AddTransactionEvent(tTransaction)),
    expect: () => [
      // Optimistic: shows added transaction
      isA<TransactionLoaded>(),
      // Rollback: restores original list with error message
      isA<TransactionLoaded>().having(
        (s) => s.errorMessage,
        'errorMessage',
        isNotNull,
      ),
    ],
  );
}
