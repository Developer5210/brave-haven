// lib/features/ai_module/domain/usecases/ai_module_firebase_usecases.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ai_message_entity.dart';
import '../entities/analytics_summary_entity.dart';
import '../repositories/ai_firebase_repository.dart';

class GetAnalyticsSummaryUseCase
    implements
        MyUseCase<
          Either<Failure, AnalyticsSummaryEntity>,
          GetAnalyticsSummaryParams
        > {
  final AiFirebaseRepository repository;

  GetAnalyticsSummaryUseCase(this.repository);

  @override
  Future<Either<Failure, AnalyticsSummaryEntity>> call({
    required GetAnalyticsSummaryParams param,
  }) {
    return repository.getAnalyticsSummary(
      interestProfileId: param.interestProfileId,
      profileName: param.profileName,
      redFlags: param.redFlags,
      greenFlags: param.greenFlags,
      timeFilter: param.timeFilter,
      forceRefresh: param.forceRefresh,
    );
  }
}

class GetAnalyticsSummaryParams {
  final String interestProfileId;
  final String profileName; // NEW
  final List<String> redFlags; // NEW
  final List<String> greenFlags; // NEW
  final TimeFilter timeFilter;
  final bool forceRefresh;

  GetAnalyticsSummaryParams({
    required this.interestProfileId,
    required this.profileName,
    required this.redFlags,
    required this.greenFlags,
    required this.timeFilter,
    this.forceRefresh = false,
  });
}

class RetryMessageUseCase
    implements MyUseCase<Either<Failure, AiMessageEntity>, RetryMessageParams> {
  final AiFirebaseRepository repository;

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

class SendTextMessageUseCase
    implements
        MyUseCase<Either<Failure, AiMessageEntity>, SendTextMessageParams> {
  final AiFirebaseRepository repository;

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

class SendVoiceMessageUseCase
    implements
        MyUseCase<Either<Failure, AiMessageEntity>, SendVoiceMessageParams> {
  final AiFirebaseRepository repository;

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
