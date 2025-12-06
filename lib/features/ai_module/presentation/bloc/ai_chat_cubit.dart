// lib/features/ai_module/presentation/cubit/ai_chat_cubit.dart

import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' as ja;

import '../../data/models/ai_message_model.dart';
import '../../domain/entities/ai_message_entity.dart';
import '../../domain/usecases/ai_module_firebase_usecases.dart';
import '../../domain/usecases/ai_module_local_usecases.dart';
import 'ai_chat_state.dart';

class AiChatCubit extends Cubit<AiChatState> {
  final SendTextMessageUseCase sendTextMessageUseCase;
  final SendVoiceMessageUseCase sendVoiceMessageUseCase;
  final GetMessagesUseCase getMessagesUseCase;
  final RetryMessageUseCase retryMessageUseCase;
  final DeleteMessageUseCase deleteMessageUseCase;
  final firebaseAuth = FirebaseAuth.instance;

  // Single audio player for all voice messages
  late final ja.AudioPlayer _audioPlayer;

  AiChatCubit({
    required this.sendTextMessageUseCase,
    required this.sendVoiceMessageUseCase,
    required this.getMessagesUseCase,
    required this.retryMessageUseCase,
    required this.deleteMessageUseCase,
  }) : super(AiChatInitial()) {
    _audioPlayer = ja.AudioPlayer();
    _setupAudioListeners();
  }

  String? _currentProfileId;

  // ========================================================================
  // AUDIO SETUP - Same pattern as EvidenceAndSosHistoryCubit
  // ========================================================================

  void _setupAudioListeners() {
    // Listen to player state changes
    _audioPlayer.playerStateStream.listen((playerState) {
      final currentState = state;
      if (currentState is! AiChatLoaded) return;

      if (currentState.playingAudioPath != null) {
        final isCompleted =
            playerState.processingState == ja.ProcessingState.completed;
        final isNotPlaying = !playerState.playing;

        if (isCompleted) {
          // Reset to beginning when completed
          _audioPlayer.seek(Duration.zero);
          _audioPlayer.pause();
          emit(currentState.copyWith(clearPlaying: true));
        } else if (isNotPlaying &&
            playerState.processingState != ja.ProcessingState.buffering) {
          // Don't clear if just buffering
          emit(currentState.copyWith(clearPlaying: true));
        }
      }
    });

    // Listen to duration changes
    _audioPlayer.durationStream.listen((duration) {
      final currentState = state;
      if (currentState is! AiChatLoaded) return;
      if (currentState.playingAudioPath == null) return;

      final durationMs = duration?.inMilliseconds ?? 0;
      final newDurations = Map<String, int>.from(currentState.audioDurations);
      newDurations[currentState.playingAudioPath!] = durationMs;

      debugPrint(
        '🎵 DURATION UPDATE: ${currentState.playingAudioPath} → $durationMs ms',
      );
      emit(currentState.copyWith(audioDurations: newDurations));
    });

    // Listen to position updates
    _audioPlayer.positionStream.listen((position) {
      final currentState = state;
      if (currentState is! AiChatLoaded) return;
      if (currentState.playingAudioPath == null) return;

      final newPositions = Map<String, int>.from(currentState.audioPositions);
      newPositions[currentState.playingAudioPath!] = position.inMilliseconds;

      emit(currentState.copyWith(audioPositions: newPositions));
    });
  }

  // ========================================================================
  // AUDIO PLAYBACK METHODS
  // ========================================================================

  /// Play/pause audio for voice messages
  Future<void> playAudio(String audioPath) async {
    final currentState = state;
    if (currentState is! AiChatLoaded) return;

    try {
      // Check file exists
      final file = File(audioPath);
      if (!await file.exists()) {
        emit(currentState.copyWith(errorMessage: 'Audio file not found'));
        return;
      }

      // If same audio, toggle play/pause
      if (currentState.playingAudioPath == audioPath) {
        if (_audioPlayer.playing) {
          await _audioPlayer.pause();
        } else {
          await _audioPlayer.play();
        }
        return;
      }

      // Stop current audio and play new one
      await _audioPlayer.stop();

      // Set new audio source
      await _audioPlayer.setFilePath(audioPath);

      // Get duration immediately after setting file
      final duration = _audioPlayer.duration;
      final durationMs = duration?.inMilliseconds ?? 0;

      debugPrint('🎵 PLAYING NEW AUDIO: $audioPath');
      debugPrint('🎵 INITIAL DURATION: $durationMs ms');

      // Update state with new playing path and initial duration
      emit(
        currentState.copyWith(
          playingAudioPath: audioPath,
          audioPositions: {
            ...currentState.audioPositions,
            audioPath: 0, // Reset position for new audio
          },
          audioDurations: {
            ...currentState.audioDurations,
            audioPath: durationMs, // Set initial duration
          },
        ),
      );

      // Start playing
      await _audioPlayer.play();
    } catch (e) {
      emit(currentState.copyWith(errorMessage: 'Playback error: $e'));
    }
  }

  /// Pause currently playing audio
  Future<void> pauseAudio() async {
    try {
      if (_audioPlayer.playing) {
        await _audioPlayer.pause();
      }
    } catch (e) {
      debugPrint('Error pausing audio: $e');
    }
  }

  /// Stop audio completely
  Future<void> stopAudio() async {
    try {
      await _audioPlayer.stop();
      final currentState = state;
      if (currentState is AiChatLoaded) {
        emit(currentState.copyWith(clearPlaying: true));
      }
    } catch (e) {
      debugPrint('Error stopping audio: $e');
    }
  }

  /// Seek audio to position
  Future<void> seekAudio(
    String audioPath,
    double dx,
    BuildContext context,
  ) async {
    final currentState = state;
    if (currentState is! AiChatLoaded) return;
    if (currentState.playingAudioPath != audioPath) return;

    final duration = _audioPlayer.duration;
    if (duration == null || duration.inMilliseconds == 0) return;

    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;

    final width = box.size.width;
    final fraction = (dx / width).clamp(0.0, 1.0);
    final position = duration * fraction;

    await _audioPlayer.seek(position);
  }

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
      emit(
        AiChatLoaded(
          messages: reversedMessages,
          playingAudioPath: null,
          audioPositions: const {},
          audioDurations: const {},
        ),
      );
    });
  }

  // ========================================================================
  // SEND TEXT MESSAGE (Optimistic UI)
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

    // Create temporary message for optimistic UI
    final tempMessage = AiMessageModel.createTemp(
      userId: userId,
      interestProfileId: interestProfileId,
      textContent: text.trim(),
    );

    // Add temp message to UI immediately
    final updatedMessages = [...currentState.messages, tempMessage];
    emit(
      currentState.copyWith(messages: updatedMessages, isSendingMessage: true),
    );

    // Call use case to analyze and save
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

        emit(
          AiChatLoaded(
            messages: messagesWithReal,
            isSendingMessage: false,
            playingAudioPath: currentState.playingAudioPath,
            audioPositions: currentState.audioPositions,
            audioDurations: currentState.audioDurations,
          ),
        );
      },
    );
  }

  // ========================================================================
  // SEND VOICE MESSAGE (Optimistic UI)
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

    // Create temp message (with "Transcribing..." as placeholder)
    final tempMessage = AiMessageModel.createTemp(
      userId: userId,
      interestProfileId: interestProfileId,
      textContent: 'Transcribing audio...',
      voicePath: audioPath,
      waveForms: waveForms,
    );

    // Add to UI immediately
    final updatedMessages = [...currentState.messages, tempMessage];
    emit(
      currentState.copyWith(messages: updatedMessages, isSendingMessage: true),
    );

    // Call use case (transcribe + analyze + save)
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

        emit(
          AiChatLoaded(
            messages: messagesWithReal,
            isSendingMessage: false,
            playingAudioPath: currentState.playingAudioPath,
            audioPositions: currentState.audioPositions,
            audioDurations: currentState.audioDurations,
          ),
        );
      },
    );
  }

  // ========================================================================
  // RETRY FAILED MESSAGE
  // ========================================================================

  Future<void> retryMessage({
    required AiMessageEntity failedMessage,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
  }) async {
    final currentState = state;
    if (currentState is! AiChatLoaded) return;

    debugPrint('🔄 Retrying message: ${failedMessage.messageId}');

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

        emit(
          AiChatLoaded(
            messages: successMessages,
            retryingMessageId: null,
            playingAudioPath: currentState.playingAudioPath,
            audioPositions: currentState.audioPositions,
            audioDurations: currentState.audioDurations,
          ),
        );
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

        emit(
          AiChatLoaded(
            messages: updatedMessages,
            playingAudioPath: currentState.playingAudioPath,
            audioPositions: currentState.audioPositions,
            audioDurations: currentState.audioDurations,
          ),
        );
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

  @override
  Future<void> close() {
    _audioPlayer.dispose();
    return super.close();
  }
}
