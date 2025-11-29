// lib/features/wake_words/presentation/cubits/wake_word_recorder/wake_word_recorder_state.dart

enum RecordingPhase { idle, recording, processing, done }

abstract class WakeWordRecorderState {
  const WakeWordRecorderState();
}

class WakeWordRecorderInitial extends WakeWordRecorderState {
  const WakeWordRecorderInitial();
}

class WakeWordRecorderCheckingModel extends WakeWordRecorderState {
  const WakeWordRecorderCheckingModel();
}

class WakeWordRecorderModelReady extends WakeWordRecorderState {
  final bool isReady;

  const WakeWordRecorderModelReady({required this.isReady});
}

class WakeWordRecorderRecording extends WakeWordRecorderState {
  final String category;
  final int countdown;

  const WakeWordRecorderRecording({
    required this.category,
    required this.countdown,
  });
}

class WakeWordRecorderProcessing extends WakeWordRecorderState {
  final String category;

  const WakeWordRecorderProcessing({required this.category});
}

class WakeWordRecorderDone extends WakeWordRecorderState {
  final String category;
  final String recognizedText;
  final String audioPath;

  const WakeWordRecorderDone({
    required this.category,
    required this.recognizedText,
    required this.audioPath,
  });
}

class WakeWordRecorderSaving extends WakeWordRecorderState {
  const WakeWordRecorderSaving();
}

class WakeWordRecorderSaved extends WakeWordRecorderState {
  const WakeWordRecorderSaved();
}

class WakeWordRecorderError extends WakeWordRecorderState {
  final String message;

  const WakeWordRecorderError(this.message);
}
