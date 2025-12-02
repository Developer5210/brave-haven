// lib/features/ai_module/data/services/voice_transcription_service.dart

import 'dart:io';
// import 'package:speech_to_text/speech_to_text.dart' as stt;

abstract class VoiceTranscriptionService {
  Future<bool> initialize();

  Future<String> transcribeAudio(String audioPath);

  Future<void> dispose();
}

class VoiceTranscriptionServiceImpl implements VoiceTranscriptionService {
  // final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isInitialized = false;

  @override
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // _isInitialized = await _speech.initialize(
      //   onError: (error) {
      //     print('Speech recognition error: $error');
      //   },
      //   onStatus: (status) {
      //     print('Speech recognition status: $status');
      //   },
      // );
      return _isInitialized;
    } catch (e) {
      print('Failed to initialize speech recognition: $e');
      return false;
    }
  }

  @override
  Future<String> transcribeAudio(String audioPath) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        throw Exception('Speech recognition not available on this device');
      }
    }

    // Check if file exists
    final audioFile = File(audioPath);
    if (!await audioFile.exists()) {
      throw Exception('Audio file not found: $audioPath');
    }

    try {
      // Note: speech_to_text doesn't support direct file transcription
      // You need to use the live listening feature during recording
      // OR use Google Cloud Speech-to-Text API directly

      // For now, we'll use Google Cloud Speech-to-Text API
      return await _transcribeWithGoogleCloud(audioPath);
    } catch (e) {
      throw Exception('Failed to transcribe audio: $e');
    }
  }

  /// Alternative: Use Google Cloud Speech-to-Text API directly
  Future<String> _transcribeWithGoogleCloud(String audioPath) async {
    // TODO: Implement Google Cloud Speech-to-Text API
    // This requires:
    // 1. Converting audio to base64
    // 2. Sending to Google Cloud Speech API
    // 3. Parsing response

    // For now, throw an error prompting implementation
    throw UnimplementedError(
      'Google Cloud Speech-to-Text integration needed. '
      'Please implement _transcribeWithGoogleCloud method.',
    );
  }

  @override
  Future<void> dispose() async {
    // Clean up resources
    // await _speech.stop();
  }
}
