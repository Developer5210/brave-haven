import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../domain/entities/jnl_entity.dart';
import '../../domain/repositories/jnl_local_repository.dart';
import '../datasources/jnl_local_datasource.dart';
import '../models/jnl_model.dart';

class AiMessageLocalRepositoryImp implements AiMessageLocalRepository {
  final _source = sl<AiMessageLocalDatasource>();

  @override
  Future<MyError?> save(MyAiMessageModel message) {
    return _source.save(message);
  }

  @override
  Future<MyError?> update(MyAiMessageModel message) {
    return _source.update(message);
  }

  @override
  Future<MyError?> delete(String messageId) {
    return _source.delete(messageId);
  }

  @override
  Future<Either<MyError, List<MyAiMessageEntity>>> getByProfile(
    String id,
  ) async {
    final res = await _source.getByProfile(id);
    return res.fold((e) => Left(e), (models) {
      final out = <MyAiMessageEntity>[];
      for (final m in models) {
        MyError? err;
        m.toEntitySafe().fold((e) => err = e, (entity) => out.add(entity));
        if (err != null) return Left(err!);
      }
      return Right(out);
    });
  }
}
