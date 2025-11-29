import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_local_repository.dart';
import '../datasources/profile_local_datasource.dart';
import '../models/profile_model.dart';

class UserLocalRepositoryImpl implements UserLocalRepository {
  final _source = sl<UserLocalDatasource>();

  @override
  Future<MyError?> saveOrUpdate(MyUserModel user) {
    return _source.saveOrUpdate(user);
  }

  @override
  Future<Either<MyError, MyUserEntity>> get() async {
    final res = await _source.get();
    return res.fold((e) => Left(e), (m) {
      final mapped = m.toEntitySafe();
      return mapped.fold((err) => Left(err), (entity) => Right(entity));
    });
  }
}
