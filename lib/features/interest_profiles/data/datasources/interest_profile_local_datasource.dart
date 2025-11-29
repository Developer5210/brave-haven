// lib/features/interest_profile/data/datasources/interest_profile_local_datasource.dart
import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../models/interest_profile_model.dart';

/// Local data source interface for interest profile operations
abstract class InterestProfileLocalDatasource {
  /// Save a new profile to local database
  Future<Either<MyError, void>> save(InterestProfileModel profile);

  /// Update an existing profile in local database
  Future<Either<MyError, void>> update(InterestProfileModel profile);

  /// Delete a profile from local database
  Future<Either<MyError, void>> delete(String profileId);

  /// Get all profiles from local database
  Future<Either<MyError, List<InterestProfileModel>>> getAll();
}
