// lib/features/wake_words/data/repositories/evidence_and_sos_repository_impl.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/evidence_entity.dart';
import '../../domain/entities/recording_status_entity.dart';
import '../../domain/entities/sos_entity.dart';
import '../../domain/repositories/evidence_and_sos_repository.dart';
import '../datasources/evidence_and_sos_datasource.dart';

class EvidenceAndSosRepositoryImpl implements EvidenceAndSosRepository {
  final EvidenceAndSosDatasource _datasource;

  EvidenceAndSosRepositoryImpl(this._datasource);

  @override
  Future<Either<Failure, List<EvidenceEntity>>> getAllEvidence() async {
    final result = await _datasource.getAllEvidence();

    return result.fold((failure) => Left(failure), (models) {
      final entities = <EvidenceEntity>[];

      for (final model in models) {
        final entityResult = model.toEntitySafe();
        if (entityResult.isLeft()) {
          return Left(
            entityResult.swap().getOrElse(() => CacheFailure('Mapping error')),
          );
        }
        entities.add(
          entityResult.getOrElse(() => throw StateError('unreachable')),
        );
      }

      return Right(entities);
    });
  }

  @override
  Future<Failure?> deleteEvidence(String evidenceId) {
    return _datasource.deleteEvidence(evidenceId);
  }

  @override
  Future<Either<Failure, List<SosEntity>>> getAllSos() async {
    final result = await _datasource.getAllSos();

    return result.fold((failure) => Left(failure), (models) {
      final entities = <SosEntity>[];

      for (final model in models) {
        final entityResult = model.toEntitySafe();
        if (entityResult.isLeft()) {
          return Left(
            entityResult.swap().getOrElse(() => CacheFailure('Mapping error')),
          );
        }
        entities.add(
          entityResult.getOrElse(() => throw StateError('unreachable')),
        );
      }

      return Right(entities);
    });
  }

  @override
  Future<Failure?> deleteSos(String sosId) {
    return _datasource.deleteSos(sosId);
  }

  @override
  Future<Either<Failure, RecordingStatusEntity>> getRecordingStatus() async {
    final result = await _datasource.getRecordingStatus();

    return result.fold(
      (failure) => Left(failure),
      (model) => model.toEntitySafe(),
    );
  }

  @override
  Future<Failure?> stopAndSaveRecording() {
    return _datasource.stopAndSaveRecording();
  }
}
