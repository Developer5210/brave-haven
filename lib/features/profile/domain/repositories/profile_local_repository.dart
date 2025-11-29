import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../data/models/profile_model.dart';
import '../entities/profile_entity.dart';

abstract class UserLocalRepository {
  Future<MyError?> saveOrUpdate(MyUserModel user);

  Future<Either<MyError, MyUserEntity>> get();
}
