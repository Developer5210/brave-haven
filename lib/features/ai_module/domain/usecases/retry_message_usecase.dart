// lib/features/ai_module/domain/usecases/retry_message_usecase.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ai_message_entity.dart';
import '../repositories/ai_message_repository.dart';

class RetryMessageUseCase
    implements MyUseCase<Either<Failure, AiMessageEntity>, RetryMessageParams> {
  final AiMessageRepository repository;

  RetryMessageUseCase(this.repository);

  @override
  Future<Either<Failure, AiMessageEntity>> call({
    required RetryMessageParams param,
  }) {
    return repository.retryMessage(
      message: param.message,
      profileName: param.profileName,
      redFlags: param.redFlags,
      greenFlags: param.greenFlags,
    );
  }
}

class RetryMessageParams {
  final AiMessageEntity message;
  final String profileName; // NEW
  final List<String> redFlags; // NEW
  final List<String> greenFlags; // NEW

  RetryMessageParams({
    required this.message,
    required this.profileName,
    required this.redFlags,
    required this.greenFlags,
  });
}
