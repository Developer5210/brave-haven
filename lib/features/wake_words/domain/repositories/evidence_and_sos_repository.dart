// lib/features/wake_words/domain/repositories/evidence_sos_repository.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/evidence_entity.dart';
import '../entities/recording_status_entity.dart';
import '../entities/sos_entity.dart';

abstract class EvidenceAndSosRepository {
  Future<Either<Failure, List<EvidenceEntity>>> getAllEvidence();

  Future<Failure?> deleteEvidence(String evidenceId);

  Future<Either<Failure, List<SosEntity>>> getAllSos();

  Future<Failure?> deleteSos(String sosId);

  Future<Either<Failure, RecordingStatusEntity>> getRecordingStatus();

  Future<Failure?> stopAndSaveRecording();
}
