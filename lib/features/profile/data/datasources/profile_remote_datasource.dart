import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../models/profile_model.dart';

abstract class UserRemoteDatasource {
  Future<MyError?> saveUser(MyUserModel user);

  Future<Either<MyError, MyUserModel>> getUser(String userId);

  Future<MyError?> updateUser(MyUserModel user);
}
