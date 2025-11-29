// lib/features/wake_words/domain/usecases/native/get_service_status_usecase.dart

import 'package:app/core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

import '../../../../../core/errors/failures.dart';
import '../../entities/service_status_entity.dart';
import '../../repositories/wake_word_native_repository.dart';

class GetServiceStatusUseCase
    implements MyUseCase<Either<Failure, ServiceStatusEntity>, dynamic> {
  final WakeWordNativeRepository repository;

  GetServiceStatusUseCase(this.repository);

  @override
  Future<Either<Failure, ServiceStatusEntity>> call({required dynamic param}) {
    return repository.getServiceStatus();
  }
}
