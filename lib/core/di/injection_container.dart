import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:spend_arc/core/network/network_info.dart';
import 'package:spend_arc/core/utils/constants.dart';
import 'package:spend_arc/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:spend_arc/features/transactions/data/datasources/transaction_local_datasource.dart';
import 'package:spend_arc/features/transactions/data/datasources/transaction_remote_datasource.dart';
import 'package:spend_arc/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:spend_arc/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:spend_arc/features/transactions/domain/usecases/add_transaction.dart';
import 'package:spend_arc/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:spend_arc/features/transactions/domain/usecases/get_transactions.dart';
import 'package:spend_arc/features/transactions/domain/usecases/update_transaction.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ===== External =====
  await Hive.initFlutter();
  final transactionsBox = await Hive.openBox(AppConstants.transactionsBox);
  final writeQueueBox = await Hive.openBox(AppConstants.writeQueueBox);

  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => transactionsBox, instanceName: 'transactionsBox');
  sl.registerLazySingleton(() => writeQueueBox, instanceName: 'writeQueueBox');

  // ===== Core =====
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl()),
  );

  // ===== Data Sources =====
  sl.registerLazySingleton<TransactionLocalDataSource>(
    () => TransactionLocalDataSourceImpl(
      transactionsBox: sl<Box>(instanceName: 'transactionsBox'),
      writeQueueBox: sl<Box>(instanceName: 'writeQueueBox'),
    ),
  );
  sl.registerLazySingleton<TransactionRemoteDataSource>(
    () => TransactionRemoteDataSourceImpl(),
  );

  // ===== Repositories =====
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(
      localDataSource: sl(),
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // ===== Use Cases =====
  sl.registerLazySingleton(() => GetTransactions(sl()));
  sl.registerLazySingleton(() => AddTransaction(sl()));
  sl.registerLazySingleton(() => UpdateTransaction(sl()));
  sl.registerLazySingleton(() => DeleteTransaction(sl()));

  // ===== BLoCs =====
  sl.registerFactory(
    () => TransactionBloc(
      getTransactions: sl(),
      addTransaction: sl(),
      updateTransaction: sl(),
      deleteTransaction: sl(),
    ),
  );
  sl.registerFactory(
    () => DashboardBloc(transactionBloc: sl()),
  );
}
