import 'package:dartz/dartz.dart';
import 'package:spend_arc/core/error/failures.dart';
import 'package:spend_arc/core/usecases/usecase.dart';
import 'package:spend_arc/features/transactions/domain/entities/transaction_entity.dart';
import 'package:spend_arc/features/transactions/domain/repositories/transaction_repository.dart';

class UpdateTransaction extends UseCase<TransactionEntity, TransactionEntity> {
  final TransactionRepository repository;

  UpdateTransaction(this.repository);

  @override
  Future<Either<Failure, TransactionEntity>> call(TransactionEntity params) {
    return repository.updateTransaction(params);
  }
}
