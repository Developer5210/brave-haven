// lib/features/wake_words/data/datasources/evidence_and_sos_datasource.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../models/evidence_model.dart';
import '../models/recording_status_model.dart';
import '../models/sos_model.dart';

abstract class EvidenceAndSosDatasource {
  Future<Either<Failure, List<EvidenceModel>>> getAllEvidence();

  Future<Failure?> deleteEvidence(String evidenceId);

  Future<Either<Failure, List<SosModel>>> getAllSos();

  Future<Failure?> deleteSos(String sosId);

  Future<Either<Failure, RecordingStatusModel>> getRecordingStatus();

  Future<Failure?> stopAndSaveRecording();
}
