import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../models/profile_model.dart';

abstract class UserLocalDatasource {
  Future<MyError?> saveOrUpdate(MyUserModel user);

  Future<Either<MyError, MyUserModel>> get();
}
