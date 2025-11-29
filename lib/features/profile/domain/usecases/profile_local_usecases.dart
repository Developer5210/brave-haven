import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/models/profile_model.dart';
import '../entities/profile_entity.dart';
import '../repositories/profile_local_repository.dart';

class MySaveOrUpdateUserUC implements MyUseCase<MyError?, MyUserModel> {
  @override
  Future<MyError?> call({required MyUserModel param}) async =>
      sl<UserLocalRepository>().saveOrUpdate(param);
}

class MyGetUserUC implements MyUseCase<Either<MyError, MyUserEntity>, dynamic> {
  @override
  Future<Either<MyError, MyUserEntity>> call({required dynamic param}) async =>
      sl<UserLocalRepository>().get();
}
