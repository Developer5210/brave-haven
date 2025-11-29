// lib/features/trusted_contacts/domain/repositories/trusted_contact_local_repository.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../entities/trusted_contact_entity.dart';

/// Repository interface for local database operations
abstract class TrustedContactLocalRepository {
  Future<Either<MyError, void>> save(TrustedContactEntity contact);

  Future<Either<MyError, void>> update(TrustedContactEntity contact);

  Future<Either<MyError, void>> delete(String contactId);

  Future<Either<MyError, List<TrustedContactEntity>>> getAll();
}
