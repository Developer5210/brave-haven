import 'package:flutter/services.dart';

/// Model for transcription result
class TranscriptionResult {
  final String text;
  final String audioPath;

  TranscriptionResult({
    required this.text,
    required this.audioPath,
  });

  factory TranscriptionResult.fromMap(Map<dynamic, dynamic> map) {
    return TranscriptionResult(
      text: map['text'] as String? ?? '',
      audioPath: map['audioPath'] as String? ?? '',
    );
  }
}

/// Abstract service interface for file transcription
abstract class VoiceTranscriptionService {
  /// Transcribe an existing audio file
  /// Returns transcribed text and the audio path
  Future<TranscriptionResult?> transcribeFile(String audioPath);
}

/// Platform channel implementation of VoiceTranscriptionService
class VoiceTranscriptionServiceImpl implements VoiceTranscriptionService {
  static const MethodChannel _channel = MethodChannel(
    'com.wakeword.detector/transcription',
  );

  @override
  Future<TranscriptionResult?> transcribeFile(String audioPath) async {
    try {
      final result = await _channel.invokeMethod('transcribeFile', {
        'audioPath': audioPath,
      });

      if (result != null && result is Map) {
        return TranscriptionResult.fromMap(result);
      }
      return null;
    } on PlatformException catch (e) {
      print('Error transcribing file: ${e.message}');
      return null;
    }
  }
}