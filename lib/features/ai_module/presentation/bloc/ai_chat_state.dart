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

  const AiChatLoaded({
    required this.messages,
    this.errorMessage,
    this.retryingMessageId,
    this.isSendingMessage = false,
  });

  AiChatLoaded copyWith({
    List<AiMessageEntity>? messages,
    String? errorMessage,
    String? retryingMessageId,
    bool? isSendingMessage,
  }) {
    return AiChatLoaded(
      messages: messages ?? this.messages,
      errorMessage: errorMessage,
      retryingMessageId: retryingMessageId,
      isSendingMessage: isSendingMessage ?? this.isSendingMessage,
    );
  }
}

class AiChatError extends AiChatState {
  final String message;

  const AiChatError(this.message);
}
