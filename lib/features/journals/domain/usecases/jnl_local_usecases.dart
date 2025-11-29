import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/models/jnl_model.dart';
import '../entities/jnl_entity.dart';
import '../repositories/jnl_local_repository.dart';

class MySaveAiMessageUC implements MyUseCase<MyError?, MyAiMessageModel> {
  @override
  Future<MyError?> call({required MyAiMessageModel param}) async =>
      sl<AiMessageLocalRepository>().save(param);
}

class MyUpdateAiMessageUC implements MyUseCase<MyError?, MyAiMessageModel> {
  @override
  Future<MyError?> call({required MyAiMessageModel param}) async =>
      sl<AiMessageLocalRepository>().update(param);
}

class MyGetAllAiMessageByProfileUC
    implements MyUseCase<Either<MyError, List<MyAiMessageEntity>>, String> {
  @override
  Future<Either<MyError, List<MyAiMessageEntity>>> call({
    required String param,
  }) async => sl<AiMessageLocalRepository>().getByProfile(param);
}

class MyDeleteAiMessageUC implements MyUseCase<MyError?, String> {
  @override
  Future<MyError?> call({required String param}) async =>
      sl<AiMessageLocalRepository>().delete(param);
}
