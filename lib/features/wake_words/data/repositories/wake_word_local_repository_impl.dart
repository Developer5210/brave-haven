// lib/features/wake_words/data/repositories/wake_word_local_repository_impl.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/evidence_entity.dart';
import '../../domain/entities/sos_entity.dart';
import '../../domain/entities/wake_word_entity.dart';
import '../../domain/repositories/wake_word_local_repository.dart';
import '../datasources/wake_word_local_datasource.dart';
import '../models/wake_word_model.dart';

class WakeWordLocalRepositoryImpl implements WakeWordLocalRepository {
  final WakeWordLocalDatasource datasource;

  WakeWordLocalRepositoryImpl(this.datasource);

  @override
  Future<Failure?> save(WakeWordModel model) async {
    return await datasource.save(model);
  }

  @override
  Future<Failure?> delete(String wakeWordId) => datasource.delete(wakeWordId);

  @override
  Future<Either<Failure, List<WakeWordEntity>>> getAll() async {
    final either = await datasource.getAll();
    return either.fold((failure) => Left(failure), (models) {
      final entities = <WakeWordEntity>[];
      Failure? error;

      for (final model in models) {
        model.toEntitySafe().fold(
          (err) => error = err,
          (entity) => entities.add(entity),
        );
        if (error != null) {
          return Left(error!);
        }
      }
      return Right(entities);
    });
  }

  @override
  Future<Either<Failure, List<EvidenceEntity>>> getAllEvidence() async {
    final result = await datasource.getAllEvidence();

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
    return datasource.deleteEvidence(evidenceId);
  }

  @override
  Future<Either<Failure, List<SosEntity>>> getAllSos() async {
    final result = await datasource.getAllSos();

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
    return datasource.deleteSos(sosId);
  }
}
