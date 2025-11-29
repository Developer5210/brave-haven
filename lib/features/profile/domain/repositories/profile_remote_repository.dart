import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../data/models/profile_model.dart';
import '../entities/profile_entity.dart';

abstract class UserRemoteRepository {
  Future<MyError?> saveUser(MyUserModel user);

  Future<Either<MyError, MyUserEntity>> getUser(String userId);

  Future<MyError?> updateUser(MyUserModel user);
}
