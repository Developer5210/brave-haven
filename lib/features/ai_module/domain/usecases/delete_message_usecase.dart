// lib/features/ai_module/domain/usecases/delete_message_usecase.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/ai_message_repository.dart';

class DeleteMessageUseCase implements MyUseCase<void, String> {
  final AiMessageRepository repository;

  DeleteMessageUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call({required String param}) {
    return repository.deleteMessage(param);
  }
}
