// lib/features/ai_module/presentation/cubit/ai_chat_cubit.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/ai_message_model.dart';
import '../../domain/entities/ai_message_entity.dart';
import '../../domain/usecases/delete_message_usecase.dart';
import '../../domain/usecases/get_messages_usecase.dart';
import '../../domain/usecases/retry_message_usecase.dart';
import '../../domain/usecases/send_text_message_usecase.dart';
import '../../domain/usecases/send_voice_message_usecase.dart';
import 'ai_chat_state.dart';

class AiChatCubit extends Cubit<AiChatState> {
  final SendTextMessageUseCase sendTextMessageUseCase;
  final SendVoiceMessageUseCase sendVoiceMessageUseCase;
  final GetMessagesUseCase getMessagesUseCase;
  final RetryMessageUseCase retryMessageUseCase;
  final DeleteMessageUseCase deleteMessageUseCase;
  final firebaseAuth = FirebaseAuth.instance;

  AiChatCubit({
    required this.sendTextMessageUseCase,
    required this.sendVoiceMessageUseCase,
    required this.getMessagesUseCase,
    required this.retryMessageUseCase,
    required this.deleteMessageUseCase,
  }) : super(AiChatInitial());

  String? _currentProfileId;

  // ========================================================================
  // LOAD MESSAGES
  // ========================================================================

  Future<void> loadMessages(String interestProfileId) async {
    _currentProfileId = interestProfileId;
    emit(AiChatLoading());

    final result = await getMessagesUseCase(param: interestProfileId);

    result.fold((failure) => emit(AiChatError(failure.message)), (messages) {
      // Reverse to show newest at bottom (chronological order)
      final reversedMessages = messages.reversed.toList();
      emit(AiChatLoaded(messages: reversedMessages));
    });
  }

  // ========================================================================
  // SEND TEXT MESSAGE (Optimistic UI)
  // NEW: Requires profile data
  // ========================================================================

  Future<void> sendTextMessage({
    required String text,
    required String interestProfileId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
  }) async {
    if (text.trim().isEmpty) return;

    final currentState = state;
    if (currentState is! AiChatLoaded) return;

    final userId = firebaseAuth.currentUser?.uid ?? 'anonymous';

    // Step 1: Create temporary message for optimistic UI
    final tempMessage = AiMessageModel.createTemp(
      userId: userId,
      interestProfileId: interestProfileId,
      textContent: text.trim(),
    );

    // Step 2: Add temp message to UI immediately
    final updatedMessages = [...currentState.messages, tempMessage];
    emit(
      currentState.copyWith(messages: updatedMessages, isSendingMessage: true),
    );

    // Step 3: Call use case to analyze and save
    final result = await sendTextMessageUseCase(
      param: SendTextMessageParams(
        text: text.trim(),
        interestProfileId: interestProfileId,
        userId: userId,
        profileName: profileName,
        redFlags: redFlags,
        greenFlags: greenFlags,
      ),
    );

    result.fold(
      // On failure: Replace temp with failed message
      (failure) {
        final failedMessage = tempMessage.copyWith(
          status: MessageStatus.failed,
          syncError: failure.message,
        );

        final messagesWithFailed = updatedMessages
            .map(
              (msg) =>
                  msg.messageId == tempMessage.messageId ? failedMessage : msg,
            )
            .toList();

        emit(
          currentState.copyWith(
            messages: messagesWithFailed,
            errorMessage: failure.message,
            isSendingMessage: false,
          ),
        );
      },
      // On success: Replace temp with real message
      (realMessage) {
        final messagesWithReal = updatedMessages
            .map(
              (msg) =>
                  msg.messageId == tempMessage.messageId ? realMessage : msg,
            )
            .toList();

        emit(AiChatLoaded(messages: messagesWithReal, isSendingMessage: false));
      },
    );
  }

  // ========================================================================
  // SEND VOICE MESSAGE (Optimistic UI)
  // NEW: Requires profile data
  // ========================================================================

  Future<void> sendVoiceMessage({
    required String audioPath,
    required String interestProfileId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
    List<double>? waveForms,
  }) async {
    final currentState = state;
    if (currentState is! AiChatLoaded) return;

    final userId = firebaseAuth.currentUser?.uid ?? 'anonymous';

    // Step 1: Create temp message (with "Transcribing..." as placeholder)
    final tempMessage = AiMessageModel.createTemp(
      userId: userId,
      interestProfileId: interestProfileId,
      textContent: 'Transcribing audio...',
      voicePath: audioPath,
      waveForms: waveForms,
    );

    // Step 2: Add to UI immediately
    final updatedMessages = [...currentState.messages, tempMessage];
    emit(
      currentState.copyWith(messages: updatedMessages, isSendingMessage: true),
    );

    // Step 3: Call use case (transcribe + analyze + save)
    final result = await sendVoiceMessageUseCase(
      param: SendVoiceMessageParams(
        audioPath: audioPath,
        interestProfileId: interestProfileId,
        userId: userId,
        profileName: profileName,
        redFlags: redFlags,
        greenFlags: greenFlags,
        waveForms: waveForms,
      ),
    );

    result.fold(
      // On failure
      (failure) {
        final failedMessage = tempMessage.copyWith(
          textContent: 'Failed to transcribe',
          status: MessageStatus.failed,
          syncError: failure.message,
        );

        final messagesWithFailed = updatedMessages
            .map(
              (msg) =>
                  msg.messageId == tempMessage.messageId ? failedMessage : msg,
            )
            .toList();

        emit(
          currentState.copyWith(
            messages: messagesWithFailed,
            errorMessage: failure.message,
            isSendingMessage: false,
          ),
        );
      },
      // On success (includes transcription + AI analysis)
      (realMessage) {
        final messagesWithReal = updatedMessages
            .map(
              (msg) =>
                  msg.messageId == tempMessage.messageId ? realMessage : msg,
            )
            .toList();

        emit(AiChatLoaded(messages: messagesWithReal, isSendingMessage: false));
      },
    );
  }

  // ========================================================================
  // RETRY FAILED MESSAGE
  // NEW: Requires profile data
  // ========================================================================

  Future<void> retryMessage({
    required AiMessageEntity failedMessage,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
  }) async {
    final currentState = state;
    if (currentState is! AiChatLoaded) return;

    print('🔄 Retrying message: ${failedMessage.messageId}');

    // Update message to "sending" status
    final updatedMessages = currentState.messages.map((msg) {
      if (msg.messageId == failedMessage.messageId) {
        return msg.copyWith(status: MessageStatus.sending, syncError: null);
      }
      return msg;
    }).toList();

    emit(
      currentState.copyWith(
        messages: updatedMessages,
        retryingMessageId: failedMessage.messageId,
      ),
    );

    // Retry analysis
    final result = await retryMessageUseCase(
      param: RetryMessageParams(
        message: failedMessage,
        profileName: profileName,
        redFlags: redFlags,
        greenFlags: greenFlags,
      ),
    );

    result.fold(
      // Still failed
      (failure) {
        final stillFailedMessages = updatedMessages.map((msg) {
          if (msg.messageId == failedMessage.messageId) {
            return msg.copyWith(
              status: MessageStatus.failed,
              syncError: failure.message,
            );
          }
          return msg;
        }).toList();

        emit(
          currentState.copyWith(
            messages: stillFailedMessages,
            errorMessage: 'Retry failed: ${failure.message}',
            retryingMessageId: null,
          ),
        );
      },
      // Success!
      (successMessage) {
        final successMessages = updatedMessages.map((msg) {
          if (msg.messageId == failedMessage.messageId) {
            return successMessage;
          }
          return msg;
        }).toList();

        emit(AiChatLoaded(messages: successMessages, retryingMessageId: null));
      },
    );
  }

  // ========================================================================
  // DELETE MESSAGE
  // ========================================================================

  Future<void> deleteMessage(String messageId) async {
    final currentState = state;
    if (currentState is! AiChatLoaded) return;

    final result = await deleteMessageUseCase(param: messageId);

    result.fold(
      (failure) {
        emit(
          currentState.copyWith(
            errorMessage: 'Failed to delete message: ${failure.message}',
          ),
        );
      },
      (_) {
        // Remove from list
        final updatedMessages = currentState.messages
            .where((msg) => msg.messageId != messageId)
            .toList();

        emit(AiChatLoaded(messages: updatedMessages));
      },
    );
  }

  // ========================================================================
  // CLEAR ERROR
  // ========================================================================

  void clearError() {
    final currentState = state;
    if (currentState is AiChatLoaded) {
      emit(currentState.copyWith(errorMessage: null));
    }
  }
}
