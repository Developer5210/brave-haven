import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../models/jnl_model.dart';

abstract class AiMessageLocalDatasource {
  Future<MyError?> save(MyAiMessageModel message);

  Future<Either<MyError, MyAiMessageModel>> get(String messageId);

  Future<Either<MyError, List<MyAiMessageModel>>> getByProfile(
    String profileId,
  );

  Future<MyError?> update(MyAiMessageModel message);

  Future<MyError?> delete(String messageId);
}
