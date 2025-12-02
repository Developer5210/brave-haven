// lib/features/ai_module/domain/usecases/send_voice_message_usecase.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ai_message_entity.dart';
import '../repositories/ai_message_repository.dart';

class SendVoiceMessageUseCase
    implements
        MyUseCase<Either<Failure, AiMessageEntity>, SendVoiceMessageParams> {
  final AiMessageRepository repository;

  SendVoiceMessageUseCase(this.repository);

  @override
  Future<Either<Failure, AiMessageEntity>> call({
    required SendVoiceMessageParams param,
  }) {
    return repository.analyzeAndSaveVoiceMessage(
      audioPath: param.audioPath,
      interestProfileId: param.interestProfileId,
      userId: param.userId,
      profileName: param.profileName,
      redFlags: param.redFlags,
      greenFlags: param.greenFlags,
      waveForms: param.waveForms,
    );
  }
}

class SendVoiceMessageParams {
  final String audioPath;
  final String interestProfileId;
  final String userId;
  final String profileName; // NEW
  final List<String> redFlags; // NEW
  final List<String> greenFlags; // NEW
  final List<double>? waveForms;

  SendVoiceMessageParams({
    required this.audioPath,
    required this.interestProfileId,
    required this.userId,
    required this.profileName,
    required this.redFlags,
    required this.greenFlags,
    this.waveForms,
  });
}
