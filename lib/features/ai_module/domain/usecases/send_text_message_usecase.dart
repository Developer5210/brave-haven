// lib/features/ai_module/domain/usecases/send_text_message_usecase.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ai_message_entity.dart';
import '../repositories/ai_message_repository.dart';

class SendTextMessageUseCase
    implements
        MyUseCase<Either<Failure, AiMessageEntity>, SendTextMessageParams> {
  final AiMessageRepository repository;

  SendTextMessageUseCase(this.repository);

  @override
  Future<Either<Failure, AiMessageEntity>> call({
    required SendTextMessageParams param,
  }) {
    return repository.analyzeAndSaveTextMessage(
      text: param.text,
      interestProfileId: param.interestProfileId,
      userId: param.userId,
      profileName: param.profileName,
      redFlags: param.redFlags,
      greenFlags: param.greenFlags,
    );
  }
}

class SendTextMessageParams {
  final String text;
  final String interestProfileId;
  final String userId;
  final String profileName; // NEW
  final List<String> redFlags; // NEW
  final List<String> greenFlags; // NEW

  SendTextMessageParams({
    required this.text,
    required this.interestProfileId,
    required this.userId,
    required this.profileName,
    required this.redFlags,
    required this.greenFlags,
  });
}
