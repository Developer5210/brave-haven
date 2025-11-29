// lib/features/interest_profile/domain/usecases/interest_profile_usecases.dart
import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/interest_profile_entity.dart';
import '../repositories/interest_profile_repository.dart';

/// Save a new interest profile
class SaveInterestProfileUseCase
    implements MyUseCase<Either<MyError, void>, InterestProfileEntity> {
  final InterestProfileRepository _repository;

  SaveInterestProfileUseCase(this._repository);

  @override
  Future<Either<MyError, void>> call({
    required InterestProfileEntity param,
  }) async {
    return _repository.saveProfile(param);
  }
}

/// Update an existing interest profile
class UpdateInterestProfileUseCase
    implements MyUseCase<Either<MyError, void>, InterestProfileEntity> {
  final InterestProfileRepository _repository;

  UpdateInterestProfileUseCase(this._repository);

  @override
  Future<Either<MyError, void>> call({
    required InterestProfileEntity param,
  }) async {
    return _repository.updateProfile(param);
  }
}

/// Delete an interest profile
class DeleteInterestProfileUseCase
    implements MyUseCase<Either<MyError, void>, String> {
  final InterestProfileRepository _repository;

  DeleteInterestProfileUseCase(this._repository);

  @override
  Future<Either<MyError, void>> call({required String param}) async {
    return _repository.deleteProfile(param);
  }
}

/// Get all interest profiles
class GetAllInterestProfilesUseCase
    implements MyUseCase<Either<MyError, List<InterestProfileEntity>>, void> {
  final InterestProfileRepository _repository;

  GetAllInterestProfilesUseCase(this._repository);

  @override
  Future<Either<MyError, List<InterestProfileEntity>>> call({
    required void param,
  }) async {
    return _repository.getAllProfiles();
  }
}
