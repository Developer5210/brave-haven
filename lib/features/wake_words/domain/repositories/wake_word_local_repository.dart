// lib/features/wake_words/domain/repositories/wake_word_local_repository.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../data/models/wake_word_model.dart';
import '../entities/evidence_entity.dart';
import '../entities/sos_entity.dart';
import '../entities/wake_word_entity.dart';

abstract class WakeWordLocalRepository {
  Future<Failure?> save(WakeWordModel model);

  Future<Failure?> delete(String wakeWordId);

  Future<Either<Failure, List<WakeWordEntity>>> getAll();

  Future<Either<Failure, List<EvidenceEntity>>> getAllEvidence();

  Future<Failure?> deleteEvidence(String evidenceId);

  Future<Either<Failure, List<SosEntity>>> getAllSos();

  Future<Failure?> deleteSos(String sosId);
}
