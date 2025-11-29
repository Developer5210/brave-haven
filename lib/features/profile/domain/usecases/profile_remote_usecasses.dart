import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/models/profile_model.dart';
import '../entities/profile_entity.dart';
import '../repositories/profile_remote_repository.dart';

// ========== Save User to Firestore ==========
class SaveUserRemoteUseCase implements MyUseCase<MyError?, MyUserModel> {
  @override
  Future<MyError?> call({required MyUserModel param}) {
    return sl<UserRemoteRepository>().saveUser(param);
  }
}

// ========== Get User from Firestore ==========
class GetUserRemoteUseCase
    implements MyUseCase<Either<MyError, MyUserEntity>, String> {
  @override
  Future<Either<MyError, MyUserEntity>> call({required String param}) {
    return sl<UserRemoteRepository>().getUser(param);
  }
}

// ========== Update User in Firestore ==========
class UpdateUserRemoteUseCase implements MyUseCase<MyError?, MyUserModel> {
  @override
  Future<MyError?> call({required MyUserModel param}) {
    return sl<UserRemoteRepository>().updateUser(param);
  }
}
