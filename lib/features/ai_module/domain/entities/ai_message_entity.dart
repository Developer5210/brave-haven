// lib/features/ai_module/domain/entities/ai_message_entity.dart

import 'gpt_analysis_entity.dart';

enum MessageStatus {
  sending,
  sent,
  failed;

  static MessageStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'sending':
        return MessageStatus.sending;
      case 'sent':
        return MessageStatus.sent;
      case 'failed':
        return MessageStatus.failed;
      default:
        return MessageStatus.sent;
    }
  }
}

/// Main AI Message entity
class AiMessageEntity {
  final String messageId;
  final String userId;
  final String interestProfileId;
  final String textContent;
  final String? transcription; // For voice messages
  final String? voicePath; // Local path to audio file
  final GptAnalysisEntity? aiResponse;
  final List<double>? waveForms;
  final bool isSynced;
  final DateTime timestamp;
  final MessageStatus status;
  final String? syncError;

  const AiMessageEntity({
    required this.messageId,
    required this.userId,
    required this.interestProfileId,
    required this.textContent,
    this.transcription,
    this.voicePath,
    this.aiResponse,
    this.waveForms,
    required this.isSynced,
    required this.timestamp,
    required this.status,
    this.syncError,
  });

  bool get isVoiceMessage => voicePath != null;

  bool get hasAnalysis => aiResponse != null;

  AiMessageEntity copyWith({
    String? messageId,
    String? userId,
    String? interestProfileId,
    String? textContent,
    String? transcription,
    String? voicePath,
    GptAnalysisEntity? aiResponse,
    List<double>? waveForms,
    bool? isSynced,
    DateTime? timestamp,
    MessageStatus? status,
    String? syncError,
  }) {
    return AiMessageEntity(
      messageId: messageId ?? this.messageId,
      userId: userId ?? this.userId,
      interestProfileId: interestProfileId ?? this.interestProfileId,
      textContent: textContent ?? this.textContent,
      transcription: transcription ?? this.transcription,
      voicePath: voicePath ?? this.voicePath,
      aiResponse: aiResponse ?? this.aiResponse,
      waveForms: waveForms ?? this.waveForms,
      isSynced: isSynced ?? this.isSynced,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      syncError: syncError ?? this.syncError,
    );
  }
}
