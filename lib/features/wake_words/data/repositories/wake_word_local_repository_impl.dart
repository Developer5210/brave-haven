// lib/features/wake_words/data/repositories/wake_word_local_repository_impl.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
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
  Future<Failure?> markAllSynced() => datasource.markAllSynced();

  @override
  Future<Failure?> markAsFailed(String wakeWordId, String error) =>
      datasource.markAsFailed(wakeWordId, error);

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
  Future<Either<Failure, List<WakeWordEntity>>> getUnsynced() async {
    final either = await datasource.getUnsynced();
    return either.fold((failure) => Left(failure), (models) {
      final entities = <WakeWordEntity>[];
      for (final model in models) {
        final result = model.toEntitySafe();
        if (result.isLeft()) {
          return Left(
            result.swap().getOrElse(
              () => CacheFailure('Wake word mapping error'),
            ),
          );
        }
        entities.add(result.getOrElse(() => throw StateError('unreachable')));
      }
      return Right(entities);
    });
  }
}
