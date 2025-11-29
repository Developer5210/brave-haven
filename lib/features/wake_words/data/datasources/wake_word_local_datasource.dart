// lib/features/wake_words/data/datasources/wake_word_local_datasource.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../models/wake_word_model.dart';

abstract class WakeWordLocalDatasource {
  Future<Failure?> save(WakeWordModel model);

  Future<Failure?> delete(String wakeWordId);

  Future<Failure?> markAllSynced();

  Future<Failure?> markAsFailed(String wakeWordId, String error);

  Future<Either<Failure, List<WakeWordModel>>> getAll();

  Future<Either<Failure, List<WakeWordModel>>> getUnsynced();

  Future<Failure?> updateEvidenceWithLocalPath(
    String evidenceId,
    String localPath,
  );
}
