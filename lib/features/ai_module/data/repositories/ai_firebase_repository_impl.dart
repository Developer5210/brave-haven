// lib/features/ai_module/data/repositories/ai_firebase_repository_impl.dart

import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/ai_message_entity.dart';
import '../../domain/entities/analytics_summary_entity.dart';
import '../../domain/repositories/ai_firebase_repository.dart';
import '../datasources/ai_firebase_datasource.dart';
import '../datasources/ai_local_datasource.dart';
import '../models/ai_message_model.dart';
import '../models/gpt_analysis_model.dart';
import '../services/voice_transcription_service.dart';

class AiFirebaseRepositoryImpl implements AiFirebaseRepository {
  final AiFirebaseDatasource firebaseDatasource;
  final AiLocalDatasource localDatasource;
  final VoiceTranscriptionService transcriptionService;

  AiFirebaseRepositoryImpl({
    required this.firebaseDatasource,
    required this.localDatasource,
    required this.transcriptionService,
  });

  @override
  Future<Either<Failure, AiMessageEntity>> analyzeAndSaveTextMessage({
    required String text,
    required String interestProfileId,
    required String userId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
  }) async {
    try {
      // Step 1: Load last 1000 messages from SQLite for conversation history
      final historyMessages = await localDatasource.getLastNMessages(
        interestProfileId: interestProfileId,
        limit: 1000,
      );

      // Step 2: Convert to history format for Firebase Function
      final conversationHistory = historyMessages.map((msg) {
        return {
          'text': msg.textContent,
          'timestamp': msg.timestamp.toIso8601String(),
        };
      }).toList();

      // Step 3: Call GPT for analysis (passing ALL data from Flutter)
      final analysis = await firebaseDatasource.analyzeMessage(
        text: text,
        interestProfileId: interestProfileId,
        profileName: profileName,
        redFlags: redFlags,
        greenFlags: greenFlags,
        conversationHistory: conversationHistory,
      );

      // Step 4: Create message with analysis
      final messageId = const Uuid().v4();
      final timestamp = DateTime.now().toUtc();

      final message = AiMessageModel(
        messageId: messageId,
        userId: userId,
        interestProfileId: interestProfileId,
        textContent: text,
        aiResponse: analysis,
        isSynced: false,
        timestamp: timestamp,
        status: MessageStatus.sent,
      );

      // Step 5: Save to local database
      await localDatasource.saveMessage(message);

      // Step 6: Mark analytics summaries as stale
      await localDatasource.markSummariesAsStale(interestProfileId);

      return Right(message.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AiMessageEntity>> analyzeAndSaveVoiceMessage({
    required String audioPath,
    required String interestProfileId,
    required String userId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
    List<double>? waveForms,
  }) async {
    try {
      // Step 1: Transcribe audio file
      TranscriptionResult? result;
      try {
        result = await transcriptionService.transcribeFile(audioPath);
      } catch (e) {
        return Left(
          ServerFailure('Failed to transcribe audio: ${e.toString()}'),
        );
      }

      if (result == null || result.text.trim().isEmpty) {
        return Left(
          ServerFailure(
            'No speech detected in audio. Please try speaking more clearly.',
          ),
        );
      }

      final transcription = result.text;
      final savedAudioPath = result.audioPath;

      // Step 2: Load conversation history
      final historyMessages = await localDatasource.getLastNMessages(
        interestProfileId: interestProfileId,
        limit: 1000,
      );

      final conversationHistory = historyMessages.map((msg) {
        return {
          'text': msg.textContent,
          'timestamp': msg.timestamp.toIso8601String(),
        };
      }).toList();

      // Step 3: Analyze transcription with GPT
      final analysis = await firebaseDatasource.analyzeMessage(
        text: transcription,
        interestProfileId: interestProfileId,
        profileName: profileName,
        redFlags: redFlags,
        greenFlags: greenFlags,
        conversationHistory: conversationHistory,
      );

      // Step 4: Create and save message
      final messageId = const Uuid().v4();
      final timestamp = DateTime.now().toUtc();

      final message = AiMessageModel(
        messageId: messageId,
        userId: userId,
        interestProfileId: interestProfileId,
        textContent: transcription,
        transcription: transcription,
        voicePath: savedAudioPath,
        aiResponse: analysis,
        waveForms: waveForms,
        isSynced: false,
        timestamp: timestamp,
        status: MessageStatus.sent,
      );

      await localDatasource.saveMessage(message);
      await localDatasource.markSummariesAsStale(interestProfileId);

      return Right(message.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AiMessageEntity>> retryMessage({
    required AiMessageEntity message,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
  }) async {
    try {
      // Load conversation history
      final historyMessages = await localDatasource.getLastNMessages(
        interestProfileId: message.interestProfileId,
        limit: 1000,
      );

      final conversationHistory = historyMessages.map((msg) {
        return {
          'text': msg.textContent,
          'timestamp': msg.timestamp.toIso8601String(),
        };
      }).toList();

      // Re-analyze the message
      final analysis = await firebaseDatasource.analyzeMessage(
        text: message.textContent,
        interestProfileId: message.interestProfileId,
        profileName: profileName,
        redFlags: redFlags,
        greenFlags: greenFlags,
        conversationHistory: conversationHistory,
      );

      // Update message with new analysis
      final updatedMessage = AiMessageModel(
        messageId: message.messageId,
        userId: message.userId,
        interestProfileId: message.interestProfileId,
        textContent: message.textContent,
        transcription: message.transcription,
        voicePath: message.voicePath,
        aiResponse: analysis,
        waveForms: message.waveForms,
        isSynced: false,
        timestamp: message.timestamp,
        status: MessageStatus.sent,
        syncError: null,
      );

      await localDatasource.updateMessage(updatedMessage);

      return Right(updatedMessage.toEntity());
    } catch (e) {
      // Update with error status
      final failedMessage = AiMessageModel(
        messageId: message.messageId,
        userId: message.userId,
        interestProfileId: message.interestProfileId,
        textContent: message.textContent,
        transcription: message.transcription,
        voicePath: message.voicePath,
        aiResponse: message.aiResponse as GptAnalysisModel?,
        waveForms: message.waveForms,
        isSynced: false,
        timestamp: message.timestamp,
        status: MessageStatus.failed,
        syncError: e.toString(),
      );

      await localDatasource.updateMessage(failedMessage);

      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AnalyticsSummaryEntity>> getAnalyticsSummary({
    required String interestProfileId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
    required TimeFilter timeFilter,
    bool forceRefresh = false,
  }) async {
    try {
      // Check cache first (unless force refresh)
      if (!forceRefresh) {
        final cached = await localDatasource.getAnalyticsSummary(
          interestProfileId: interestProfileId,
          timeFilter: timeFilter,
        );

        if (cached != null && !cached.isStale) {
          return Right(cached.toEntity());
        }
      }

      // Load messages for the time filter
      final messages = await localDatasource.getMessagesForTimeFilter(
        interestProfileId: interestProfileId,
        timeFilter: timeFilter,
      );

      // Limit to last 1000 messages
      final limitedMessages = messages.length > 1000
          ? messages.sublist(messages.length - 1000)
          : messages;

      // Convert to format expected by Firebase Function
      final messagesFormatted = limitedMessages.map((msg) {
        return {
          'text': msg.textContent,
          'timestamp': msg.timestamp.toIso8601String(),
          'ai_response': msg.aiResponse != null
              ? {
                  'concern_level': msg.aiResponse!.concernLevel.name,
                  'flags_mentioned': {
                    'red': msg.aiResponse!.flagsDetected.red,
                    'green': msg.aiResponse!.flagsDetected.green,
                  },
                }
              : null,
        };
      }).toList();

      // Generate new summary from Firebase
      final summary = await firebaseDatasource.generateAnalyticsSummary(
        interestProfileId: interestProfileId,
        profileName: profileName,
        redFlags: redFlags,
        greenFlags: greenFlags,
        timeFilter: timeFilter,
        messages: messagesFormatted,
      );

      // Save to cache
      await localDatasource.saveAnalyticsSummary(summary);

      return Right(summary.toEntity());
    } catch (e) {
      // Fallback to stale cache if available
      try {
        final cached = await localDatasource.getAnalyticsSummary(
          interestProfileId: interestProfileId,
          timeFilter: timeFilter,
        );

        if (cached != null) {
          return Right(cached.toEntity());
        }
      } catch (_) {
        // Ignore cache errors
      }

      return Left(ServerFailure(e.toString()));
    }
  }
}
