// lib/features/interest_profile/domain/repositories/interest_profile_repository.dart
import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../entities/interest_profile_entity.dart';

/// Repository interface defining all interest profile operations
abstract class InterestProfileRepository {
  /// Save a new profile
  Future<Either<MyError, void>> saveProfile(InterestProfileEntity profile);

  /// Update an existing profile
  Future<Either<MyError, void>> updateProfile(InterestProfileEntity profile);

  /// Delete a profile by ID
  Future<Either<MyError, void>> deleteProfile(String profileId);

  /// Get all profiles
  Future<Either<MyError, List<InterestProfileEntity>>> getAllProfiles();
}
