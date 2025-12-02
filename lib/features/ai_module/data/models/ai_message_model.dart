// lib/features/ai_module/data/models/ai_message_model.dart

import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../domain/entities/ai_message_entity.dart';
import '../../domain/entities/gpt_analysis_entity.dart';
import 'gpt_analysis_model.dart';

class AiMessageModel extends AiMessageEntity {
  const AiMessageModel({
    required super.messageId,
    required super.userId,
    required super.interestProfileId,
    required super.textContent,
    super.transcription,
    super.voicePath,
    super.aiResponse,
    super.waveForms,
    required super.isSynced,
    required super.timestamp,
    required super.status,
    super.syncError,
  });

  /// From SQLite row
  factory AiMessageModel.fromDbRow(Map<String, dynamic> row) {
    // Parse ai_response JSON
    GptAnalysisModel? aiResponse;
    final aiResponseJson = row['ai_response'] as String?;
    if (aiResponseJson != null &&
        aiResponseJson.isNotEmpty &&
        aiResponseJson != '{}') {
      aiResponse = GptAnalysisModel.fromDbJson(aiResponseJson);
    }

    // Parse wave_forms JSON
    List<double>? waveForms;
    final waveFormsJson = row['wave_forms'] as String?;
    if (waveFormsJson != null &&
        waveFormsJson.isNotEmpty &&
        waveFormsJson != '[]') {
      try {
        final list = jsonDecode(waveFormsJson) as List<dynamic>;
        waveForms = list.map((e) => (e as num).toDouble()).toList();
      } catch (e) {
        waveForms = null;
      }
    }

    // Parse timestamp
    DateTime timestamp;
    final timestampStr = row['timestamp'] as String;
    try {
      timestamp = DateTime.parse(timestampStr).toUtc();
    } catch (e) {
      timestamp = DateTime.now().toUtc();
    }

    return AiMessageModel(
      messageId: row['message_id'] as String,
      userId: row['user_id'] as String,
      interestProfileId: row['interest_profile_id'] as String,
      textContent: row['text_content'] as String,
      transcription: row['transcription'] as String?,
      voicePath: row['voice_path'] as String?,
      aiResponse: aiResponse,
      waveForms: waveForms,
      isSynced: (row['is_synced'] as String) == 'true',
      timestamp: timestamp,
      status: MessageStatus.fromString(row['status'] as String),
      syncError: row['sync_error'] as String?,
    );
  }

  /// To SQLite row
  Map<String, dynamic> toDbRow() {
    return {
      'message_id': messageId,
      'user_id': userId,
      'interest_profile_id': interestProfileId,
      'text_content': textContent,
      'transcription': transcription,
      'voice_path': voicePath,
      'ai_response': aiResponse != null
          ? (aiResponse as GptAnalysisModel).toDbJson()
          : '{}',
      'wave_forms': waveForms != null ? jsonEncode(waveForms) : null,
      'is_synced': isSynced ? 'true' : 'false',
      'timestamp': timestamp.toUtc().toIso8601String(),
      'status': status.name,
      'sync_error': syncError,
    };
  }

  /// Create temporary message for optimistic UI
  factory AiMessageModel.createTemp({
    required String userId,
    required String interestProfileId,
    required String textContent,
    String? voicePath,
    List<double>? waveForms,
  }) {
    return AiMessageModel(
      messageId: 'temp_${const Uuid().v4()}',
      userId: userId,
      interestProfileId: interestProfileId,
      textContent: textContent,
      voicePath: voicePath,
      waveForms: waveForms,
      isSynced: false,
      timestamp: DateTime.now().toUtc(),
      status: MessageStatus.sending,
    );
  }

  AiMessageEntity toEntity() => this;

  AiMessageModel copyWith({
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
    return AiMessageModel(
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
