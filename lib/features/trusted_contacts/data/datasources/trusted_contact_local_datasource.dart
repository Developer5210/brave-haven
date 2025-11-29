// lib/features/trusted_contacts/data/datasources/trusted_contact_local_datasource.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../models/trusted_contact_model.dart';

/// Local database operations for trusted contacts
abstract class TrustedContactLocalDatasource {
  Future<Either<MyError, void>> save(TrustedContactModel contact);

  Future<Either<MyError, void>> update(TrustedContactModel contact);

  Future<Either<MyError, void>> delete(String contactId);

  Future<Either<MyError, List<TrustedContactModel>>> getAll();
}
