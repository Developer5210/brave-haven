// lib/features/interest_profile/data/repositories/interest_profile_repository_impl.dart
import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../domain/entities/interest_profile_entity.dart';
import '../../domain/repositories/interest_profile_repository.dart';
import '../datasources/interest_profile_local_datasource.dart';
import '../models/interest_profile_model.dart';

class InterestProfileRepositoryImpl implements InterestProfileRepository {
  final InterestProfileLocalDatasource _datasource;

  InterestProfileRepositoryImpl(this._datasource);

  @override
  Future<Either<MyError, void>> saveProfile(
    InterestProfileEntity profile,
  ) async {
    final model = InterestProfileModel.fromEntity(profile);
    return _datasource.save(model);
  }

  @override
  Future<Either<MyError, void>> updateProfile(
    InterestProfileEntity profile,
  ) async {
    final model = InterestProfileModel.fromEntity(profile);
    return _datasource.update(model);
  }

  @override
  Future<Either<MyError, void>> deleteProfile(String profileId) async {
    return _datasource.delete(profileId);
  }

  @override
  Future<Either<MyError, List<InterestProfileEntity>>> getAllProfiles() async {
    final result = await _datasource.getAll();

    return result.fold(
      (error) => Left(error),
      (models) => _convertModelsToEntities(models),
    );
  }

  // ========== Helper Methods ==========

  Either<MyError, List<InterestProfileEntity>> _convertModelsToEntities(
    List<InterestProfileModel> models,
  ) {
    final entities = <InterestProfileEntity>[];

    for (final model in models) {
      final entityResult = model.toEntitySafe();

      // If any conversion fails, return the error immediately
      final error = entityResult.fold((err) => err, (entity) {
        entities.add(entity);
        return null;
      });

      if (error != null) return Left(error);
    }

    return Right(entities);
  }
}
