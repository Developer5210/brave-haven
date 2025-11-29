// lib/features/wake_words/domain/usecases/local/get_unsynced_wake_words_usecase.dart

import 'package:app/core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

import '../../../../../core/errors/failures.dart';
import '../../entities/wake_word_entity.dart';
import '../../repositories/wake_word_local_repository.dart';

class GetUnsyncedWakeWordsUseCase
    implements MyUseCase<Either<Failure, List<WakeWordEntity>>, dynamic> {
  final WakeWordLocalRepository repository;

  GetUnsyncedWakeWordsUseCase(this.repository);

  @override
  Future<Either<Failure, List<WakeWordEntity>>> call({required dynamic param}) {
    return repository.getUnsynced();
  }
}
