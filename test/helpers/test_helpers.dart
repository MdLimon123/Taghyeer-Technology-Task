import 'package:mocktail/mocktail.dart';
import 'package:spend_arc/core/network/network_info.dart';
import 'package:spend_arc/features/transactions/data/datasources/transaction_local_datasource.dart';
import 'package:spend_arc/features/transactions/data/datasources/transaction_remote_datasource.dart';
import 'package:spend_arc/features/transactions/domain/entities/transaction_entity.dart';
import 'package:spend_arc/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:spend_arc/features/transactions/domain/usecases/add_transaction.dart';
import 'package:spend_arc/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:spend_arc/features/transactions/domain/usecases/get_transactions.dart';
import 'package:spend_arc/features/transactions/domain/usecases/update_transaction.dart';

// Mock classes
class MockTransactionRepository extends Mock implements TransactionRepository {}

class MockTransactionLocalDataSource extends Mock
    implements TransactionLocalDataSource {}

class MockTransactionRemoteDataSource extends Mock
    implements TransactionRemoteDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

class MockGetTransactions extends Mock implements GetTransactions {}

class MockAddTransaction extends Mock implements AddTransaction {}

class MockUpdateTransaction extends Mock implements UpdateTransaction {}

class MockDeleteTransaction extends Mock implements DeleteTransaction {}

// Test data
final tTransaction = TransactionEntity(
  id: 'test-id-1',
  title: 'Test Lunch',
  amount: 250.0,
  category: 'Food',
  date: DateTime(2026, 5, 21),
  type: TransactionType.expense,
);

final tTransaction2 = TransactionEntity(
  id: 'test-id-2',
  title: 'Salary',
  amount: 50000.0,
  category: 'Other',
  date: DateTime(2026, 5, 21),
  type: TransactionType.income,
);

final tTransactionList = [tTransaction, tTransaction2];
