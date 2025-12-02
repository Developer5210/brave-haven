// lib/features/ai_module/domain/usecases/get_messages_usecase.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ai_message_entity.dart';
import '../repositories/ai_message_repository.dart';

class GetMessagesUseCase
    implements MyUseCase<Either<Failure, List<AiMessageEntity>>, String> {
  final AiMessageRepository repository;

  GetMessagesUseCase(this.repository);

  @override
  Future<Either<Failure, List<AiMessageEntity>>> call({required String param}) {
    return repository.getMessagesByProfile(param);
  }
}
