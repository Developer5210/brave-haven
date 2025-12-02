// lib/features/ai_module/data/services/live_voice_recorder.dart

import 'dart:async';

// import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:record/record.dart';

class LiveVoiceRecorder {
  // final stt.SpeechToText _speech = stt.SpeechToText();
  final AudioRecorder _recorder = AudioRecorder();

  String _transcription = '';
  bool _isListening = false;
  bool _isRecording = false;

  // Future<bool> initialize() async {
  //   return await _speech.initialize();
  // }

  /// Start recording and live transcription simultaneously
  Future<void> startRecordingWithTranscription({
    required String outputPath,
    required void Function(String transcription) onTranscription,
  }) async {
    // Start audio recording
    if (await _recorder.hasPermission()) {
      await _recorder.start(const RecordConfig(), path: outputPath);
      _isRecording = true;
    }

    // Start live transcription
    // await _speech.listen(
    //   onResult: (result) {
    //     _transcription = result.recognizedWords;
    //     onTranscription(_transcription);
    //   },
    //   listenFor: const Duration(minutes: 5), // Max duration
    //   pauseFor: const Duration(seconds: 3),
    //   partialResults: true,
    //   cancelOnError: false,
    // );
    _isListening = true;
  }

  /// Stop recording and transcription
  Future<String> stopRecording() async {
    String finalTranscription = _transcription;

    // if (_isListening) {
    //   await _speech.stop();
    //   _isListening = false;
    // }

    if (_isRecording) {
      await _recorder.stop();
      _isRecording = false;
    }

    return finalTranscription;
  }

  void dispose() {
    // _speech.stop();
    _recorder.dispose();
  }
}
