// lib/features/wake_words/data/datasources/wake_word_local_datasource.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../models/evidence_model.dart';
import '../models/sos_model.dart';
import '../models/wake_word_model.dart';

abstract class WakeWordLocalDatasource {
  Future<Failure?> save(WakeWordModel model);

  Future<Failure?> delete(String wakeWordId);

  Future<Either<Failure, List<WakeWordModel>>> getAll();

  Future<Failure?> updateEvidenceWithLocalPath(
    String evidenceId,
    String localPath,
  );

  Future<Either<Failure, List<EvidenceModel>>> getAllEvidence();

  Future<Failure?> deleteEvidence(String evidenceId);

  Future<Either<Failure, List<SosModel>>> getAllSos();

  Future<Failure?> deleteSos(String sosId);
}
