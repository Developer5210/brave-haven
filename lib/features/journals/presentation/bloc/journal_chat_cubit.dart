import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/service_locator.dart';
import '../../../interest_profiles/domain/entities/interest_profile_entity.dart';
import '../../data/models/ai_request_model.dart';
import '../../data/models/ai_response_model.dart';
import '../../data/models/jnl_model.dart';
import '../../domain/entities/jnl_entity.dart';
import '../../domain/repositories/ai_msg_repository.dart';
import '../../domain/usecases/jnl_local_usecases.dart';

part 'journal_chat_state.dart';

class AudioPlaybackState {
  int lastPosition = 0;
  int maxDuration = 0;
  bool isPrepared = false;
}

class JournalChatCubit extends Cubit<JournalChatState> {
  final InterestProfileEntity profile;

  JournalChatCubit({required this.profile}) : super(JournalChatInitial());

  Future<void> loadMessages() async {
    emit(JournalChatLoading());
    final either = await sl<MyGetAllAiMessageByProfileUC>().call(
      param: profile.profileId,
    );
    either.fold(
      (error) => emit(
        JournalChatLoaded(
          messages: [],
          downloadingKey: null,
          retryingMessageId: null,
          errorMessage: error.message,
        ),
      ),
      (messages) {
        final ordered = messages.reversed.toList();
        emit(
          JournalChatLoaded(
            messages: ordered,
            downloadingKey: null,
            retryingMessageId: null,
          ),
        );
      },
    );
  }

  Future<void> sendTextMessage(String text) async {
    final currentState = state;
    if (currentState is! JournalChatLoaded) return;
    final tempMessage = _createTempMessage(text: text);
    if (tempMessage == null) {
      emit(currentState.copyWith(errorMessage: 'Failed to create message'));
      return;
    }
    // Add temp message
    emit(
      currentState.copyWith(
        messages: [...currentState.messages, tempMessage],
        errorMessage: null,
      ),
    );
    // Send to API
    final result = await sl<AiMessageFunctionRepository>().analyzeText(
      text,
      profile.profileId,
    );
    final messageEntity = result.model.toEntitySafe().fold(
      (error) => null,
      (entity) => entity,
    );
    if (messageEntity == null) {
      // Keep temp message but mark as failed
      final updatedMessages = currentState.messages.map((m) {
        if (m.messageId == tempMessage.messageId) {
          return MyAiMessageEntity(
            isSynced: m.isSynced,
            syncError: m.syncError,
            userId: m.userId,
            messageId: m.messageId,
            interestProfileId: m.interestProfileId,
            request: m.request,
            response: m.response,
            lastModifiedAt: m.lastModifiedAt,
            waveForms: m.waveForms,
            status: MessageStatus.failed,
          );
        }
        return m;
      }).toList();
      emit(
        currentState.copyWith(
          messages: updatedMessages,
          errorMessage: 'Failed to analyze message',
        ),
      );
      return;
    }
    await _saveMessage(result);
    // Get the latest state
    final latestState = state;
    if (latestState is! JournalChatLoaded) return;
    // Update message
    final updatedMessages = latestState.messages.map((m) {
      return m.messageId == tempMessage.messageId ? messageEntity : m;
    }).toList();
    emit(
      latestState.copyWith(
        messages: updatedMessages,
        errorMessage: result.error != null ? result.error!.message : null,
      ),
    );
  }

  Future<void> sendVoiceMessage(String voicePath) async {
    final currentState = state;
    if (currentState is! JournalChatLoaded) return;
    final tempMessage = _createTempMessage(voicePath: voicePath);
    if (tempMessage == null) {
      emit(currentState.copyWith(errorMessage: 'Failed to create message'));
      return;
    }
    emit(
      currentState.copyWith(
        messages: [...currentState.messages, tempMessage],
        errorMessage: null,
      ),
    );
    final result = await sl<AiMessageFunctionRepository>().analyzeAudio(
      voicePath,
      profile.profileId,
    );
    final messageEntity = result.model.toEntitySafe().fold(
      (error) => null,
      (entity) => entity,
    );
    if (messageEntity == null) {
      // Keep temp message but mark as failed
      final updatedMessages = currentState.messages.map((m) {
        if (m.messageId == tempMessage.messageId) {
          return MyAiMessageEntity(
            isSynced: m.isSynced,
            syncError: m.syncError,
            userId: m.userId,
            messageId: m.messageId,
            interestProfileId: m.interestProfileId,
            request: m.request,
            response: m.response,
            lastModifiedAt: m.lastModifiedAt,
            waveForms: m.waveForms,
            status: MessageStatus.failed,
          );
        }
        return m;
      }).toList();
      emit(
        currentState.copyWith(
          messages: updatedMessages,
          errorMessage: 'Failed to analyze audio',
        ),
      );
      return;
    }
    await _saveMessage(result);
    // Get the latest state
    final latestState = state;
    if (latestState is! JournalChatLoaded) return;
    final updatedMessages = latestState.messages.map((m) {
      return m.messageId == tempMessage.messageId ? messageEntity : m;
    }).toList();
    emit(
      latestState.copyWith(
        messages: updatedMessages,
        errorMessage: result.error?.message,
      ),
    );
  }

  Future<void> retryMessage(MyAiMessageEntity message) async {
    final currentState = state;
    if (currentState is! JournalChatLoaded) return;
    print('🔄 [RETRY] Started for message: ${message.messageId}');
    try {
      // ==================== STEP 1: Set Status to SENDING ====================
      final sendingMessages = currentState.messages.map((m) {
        if (m.messageId == message.messageId) {
          return m.copyWith(status: MessageStatus.sending);
        }
        return m;
      }).toList();
      if (isClosed) return;
      emit(
        currentState.copyWith(
          messages: sendingMessages,
          retryingMessageId: message.messageId,
          errorMessage: null,
        ),
      );
      print('📤 [RETRY] Status set to SENDING');
      // ==================== STEP 2: Call API ====================
      final text = message.request.text;
      final voicePath = message.request.voicePath;
      MyAiMessageRepoModel? result;
      if (text != null && text.trim().isNotEmpty) {
        print('📝 [RETRY] Analyzing text...');
        result = await sl<AiMessageFunctionRepository>().analyzeText(
          text,
          profile.profileId,
        );
      } else if (voicePath != null && voicePath.trim().isNotEmpty) {
        print('🎤 [RETRY] Analyzing audio...');
        result = await sl<AiMessageFunctionRepository>().analyzeAudio(
          voicePath,
          profile.profileId,
        );
      } else {
        print('❌ [RETRY] No text or voice path found');
        throw Exception('No content to retry');
      }
      // ==================== STEP 3: Get Latest State ====================
      final latestState = state;
      if (latestState is! JournalChatLoaded) {
        print('⚠️ [RETRY] State changed, aborting');
        return;
      }
      // ==================== STEP 4: Check Result ====================
      print('📦 [RETRY] Result received - Has error: ${result.error != null}');
      if (result.error != null) {
        throw Exception(result.error!.message);
      }
      // ==================== STEP 5: SUCCESS - Convert to Entity ====================
      print('✅ [RETRY] API call successful, converting to entity...');
      final model = result.model.copyWith(
        messageId: message.messageId,
        lastModifiedAt: message.lastModifiedAt,
      );
      final messageEntity = model.toEntitySafe().fold(
        (error) {
          print('❌ [RETRY] Entity conversion failed: $error');
          throw Exception('Failed to convert response: ${error.message}');
        },
        (entity) {
          print('✅ [RETRY] Entity converted successfully');
          return entity;
        },
      );
      // ==================== STEP 6: Update Database ====================
      print('💾 [RETRY] Updating database...');
      await _updateMessage(message.messageId, model);
      print('✅ [RETRY] Database updated');
      if (isClosed) return;
      // ==================== STEP 7: Create SUCCESS Message with SENT Status ====================
      final successMessage = messageEntity.copyWith(status: MessageStatus.sent);
      print('✅ [RETRY] Message status set to SENT');
      // ==================== STEP 8: Update Messages List ====================
      final successMessages = latestState.messages.map((m) {
        return m.messageId == message.messageId ? successMessage : m;
      }).toList();
      // ==================== STEP 9: Emit SUCCESS State ====================
      if (isClosed) return;
      emit(
        latestState.copyWith(
          messages: successMessages,
          retryingMessageId: null, // ✅ Clear retry flag
          errorMessage: null, // ✅ Clear any error
        ),
      );
      print('🎉 [RETRY] SUCCESS - State emitted with SENT status');
    } catch (e, stackTrace) {
      // ==================== FAILURE HANDLING ====================
      print('💥 [RETRY] FAILED with error: $e');
      print('Stack trace: $stackTrace');
      final latestState = state;
      if (latestState is! JournalChatLoaded) {
        print('⚠️ [RETRY] State changed during error handling');
        return;
      }
      // Set status to FAILED
      final failedMessages = latestState.messages.map((m) {
        if (m.messageId == message.messageId) {
          return m.copyWith(status: MessageStatus.failed);
        }
        return m;
      }).toList();
      // Emit FAILED state
      if (isClosed) return;
      emit(
        latestState.copyWith(
          messages: failedMessages,
          retryingMessageId: null, // ✅ Clear retry flag
          errorMessage: 'Retry failed: ${e.toString()}',
        ),
      );
      print('⚠️ [RETRY] FAILED - State emitted with FAILED status');
    }
  }

  Future<void> deleteMessage(MyAiMessageEntity message) async {
    final currentState = state;
    if (currentState is! JournalChatLoaded) return;
    final error = await sl<MyDeleteAiMessageUC>().call(
      param: message.messageId,
    );
    if (error != null) {
      emit(currentState.copyWith(errorMessage: error.message));
      return;
    }
    final updatedMessages = currentState.messages
        .where((m) => m.messageId != message.messageId)
        .toList();
    emit(currentState.copyWith(messages: updatedMessages, errorMessage: null));
  }

  void updateDownloadingKey(String? key) {
    if (state is JournalChatLoaded) {
      emit((state as JournalChatLoaded).copyWith(downloadingKey: key));
    }
  }

  void updateResolvedPath(String messageId, String localPath) {
    if (state is JournalChatLoaded) {
      final currentState = state as JournalChatLoaded;
      final updatedPaths = Map<String, String>.from(currentState.resolvedPaths);
      updatedPaths[messageId] = localPath;
      emit(currentState.copyWith(resolvedPaths: updatedPaths));
    }
  }

  void clearError() {
    if (state is JournalChatLoaded) {
      emit((state as JournalChatLoaded).copyWith(errorMessage: null));
    }
  }

  MyAiMessageEntity? _createTempMessage({String? text, String? voicePath}) {
    return MyAiMessageModel(
      userId: 'user-id',
      messageId: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      interestProfileId: profile.profileId,
      request: MyAiMsgRequestModel(text: text, voicePath: voicePath),
      response: MyAiMsgResponseModel.empty(),
      status: MessageStatus.sending,
      lastModifiedAt: DateTime.now(),
      isSynced: false,
      waveForms: null,
      syncError: null,
    ).toEntitySafe().fold((error) => null, (entity) => entity);
  }

  Future<void> _saveMessage(MyAiMessageRepoModel repoModel) async {
    await sl<MySaveAiMessageUC>().call(param: repoModel.model);
  }

  Future<void> _updateMessage(String messageId, MyAiMessageModel model) async {
    await sl<MyUpdateAiMessageUC>().call(param: model);
  }
}
