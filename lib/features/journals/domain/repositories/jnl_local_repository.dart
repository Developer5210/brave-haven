import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../data/models/jnl_model.dart';
import '../entities/jnl_entity.dart';

abstract class AiMessageLocalRepository {
  Future<MyError?> save(MyAiMessageModel message);

  Future<Either<MyError, List<MyAiMessageEntity>>> getByProfile(String id);

  Future<MyError?> update(MyAiMessageModel message);

  Future<MyError?> delete(String messageId);
}
