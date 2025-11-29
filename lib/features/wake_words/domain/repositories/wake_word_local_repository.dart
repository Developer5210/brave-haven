// lib/features/wake_words/domain/repositories/wake_word_local_repository.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../data/models/wake_word_model.dart';
import '../entities/wake_word_entity.dart';

abstract class WakeWordLocalRepository {
  Future<Failure?> save(WakeWordModel model);

  Future<Failure?> delete(String wakeWordId);

  Future<Failure?> markAllSynced();

  Future<Failure?> markAsFailed(String wakeWordId, String error);

  Future<Either<Failure, List<WakeWordEntity>>> getAll();

  Future<Either<Failure, List<WakeWordEntity>>> getUnsynced();
}
