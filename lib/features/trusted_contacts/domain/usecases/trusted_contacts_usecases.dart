// lib/features/trusted_contacts/domain/usecases/trusted_contact_usecases.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/trusted_contact_entity.dart';
import '../repositories/trusted_contact_local_repository.dart';

/// Save a new trusted contact
class SaveTrustedContactUseCase
    implements MyUseCase<Either<MyError, void>, TrustedContactEntity> {
  final TrustedContactLocalRepository _repository;

  SaveTrustedContactUseCase(this._repository);

  @override
  Future<Either<MyError, void>> call({
    required TrustedContactEntity param,
  }) async {
    return _repository.save(param);
  }
}

/// Update an existing trusted contact
class UpdateTrustedContactUseCase
    implements MyUseCase<Either<MyError, void>, TrustedContactEntity> {
  final TrustedContactLocalRepository _repository;

  UpdateTrustedContactUseCase(this._repository);

  @override
  Future<Either<MyError, void>> call({
    required TrustedContactEntity param,
  }) async {
    return _repository.update(param);
  }
}

/// Delete a trusted contact
class DeleteTrustedContactUseCase
    implements MyUseCase<Either<MyError, void>, String> {
  final TrustedContactLocalRepository _repository;

  DeleteTrustedContactUseCase(this._repository);

  @override
  Future<Either<MyError, void>> call({required String param}) async {
    return _repository.delete(param);
  }
}

/// Get all trusted contacts
class GetAllTrustedContactsUseCase
    implements MyUseCase<Either<MyError, List<TrustedContactEntity>>, void> {
  final TrustedContactLocalRepository _repository;

  GetAllTrustedContactsUseCase(this._repository);

  @override
  Future<Either<MyError, List<TrustedContactEntity>>> call({
    required void param,
  }) async {
    return _repository.getAll();
  }
}
