import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../data/models/profile_model.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_remote_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class UserRemoteRepositoryImpl implements UserRemoteRepository {
  final _source = sl<UserRemoteDatasource>();

  @override
  Future<MyError?> saveUser(MyUserModel user) {
    return _source.saveUser(user);
  }

  @override
  Future<Either<MyError, MyUserEntity>> getUser(String userId) async {
    final res = await _source.getUser(userId);
    return res.fold((error) => Left(error), (model) {
      final entityResult = model.toEntitySafe();
      return entityResult.fold((err) => Left(err), (entity) => Right(entity));
    });
  }

  @override
  Future<MyError?> updateUser(MyUserModel user) {
    return _source.updateUser(user);
  }
}
