// lib/features/trusted_contacts/data/repositories/trusted_contact_local_repository_impl.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../domain/entities/trusted_contact_entity.dart';
import '../../domain/repositories/trusted_contact_local_repository.dart';
import '../datasources/trusted_contact_local_datasource.dart';
import '../models/trusted_contact_model.dart';

class TrustedContactLocalRepositoryImpl
    implements TrustedContactLocalRepository {
  final TrustedContactLocalDatasource datasource;

  TrustedContactLocalRepositoryImpl(this.datasource);

  @override
  Future<Either<MyError, void>> save(TrustedContactEntity contact) async {
    final model = TrustedContactModel.fromEntity(contact);
    return await datasource.save(model);
  }

  @override
  Future<Either<MyError, void>> update(TrustedContactEntity contact) async {
    final model = TrustedContactModel.fromEntity(contact);
    return await datasource.update(model);
  }

  @override
  Future<Either<MyError, void>> delete(String contactId) async {
    return await datasource.delete(contactId);
  }

  @override
  Future<Either<MyError, List<TrustedContactEntity>>> getAll() async {
    final result = await datasource.getAll();

    return result.fold(
      (error) => Left(error),
      (models) => _convertModelsToEntities(models),
    );
  }

  // ==================== Helper Methods ====================

  Either<MyError, List<TrustedContactEntity>> _convertModelsToEntities(
    List<TrustedContactModel> models,
  ) {
    final entities = <TrustedContactEntity>[];

    for (final model in models) {
      final entityResult = model.toEntity();

      if (entityResult.isLeft()) {
        // Return first error encountered
        return entityResult.fold(
          (error) => Left(error),
          (_) => throw Exception('Unexpected state'),
        );
      }

      entityResult.fold((_) {}, (entity) => entities.add(entity));
    }

    return Right(entities);
  }
}
