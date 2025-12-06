// lib/features/ai_module/presentation/cubit/ai_chat_state.dart

import '../../domain/entities/ai_message_entity.dart';

abstract class AiChatState {
  const AiChatState();
}

class AiChatInitial extends AiChatState {}

class AiChatLoading extends AiChatState {}

class AiChatLoaded extends AiChatState {
  final List<AiMessageEntity> messages;
  final String? errorMessage;
  final String? retryingMessageId;
  final bool isSendingMessage;

  // Audio playback state - same pattern as EvidenceAndSosHistoryCubit
  final String? playingAudioPath;
  final Map<String, int> audioPositions;
  final Map<String, int> audioDurations;

  const AiChatLoaded({
    required this.messages,
    this.errorMessage,
    this.retryingMessageId,
    this.isSendingMessage = false,
    this.playingAudioPath,
    this.audioPositions = const {},
    this.audioDurations = const {},
  });

  AiChatLoaded copyWith({
    List<AiMessageEntity>? messages,
    String? errorMessage,
    String? retryingMessageId,
    bool? isSendingMessage,
    String? playingAudioPath,
    Map<String, int>? audioPositions,
    Map<String, int>? audioDurations,
    bool clearPlaying = false,
  }) {
    return AiChatLoaded(
      messages: messages ?? this.messages,
      errorMessage: errorMessage,
      retryingMessageId: retryingMessageId,
      isSendingMessage: isSendingMessage ?? this.isSendingMessage,
      playingAudioPath: clearPlaying
          ? null
          : (playingAudioPath ?? this.playingAudioPath),
      audioPositions: audioPositions ?? this.audioPositions,
      audioDurations: audioDurations ?? this.audioDurations,
    );
  }
}

class AiChatError extends AiChatState {
  final String message;

  const AiChatError(this.message);
}
