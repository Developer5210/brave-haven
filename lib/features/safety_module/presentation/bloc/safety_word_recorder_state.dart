//
enum RecordingPhase { idle, recording, processing, done }

abstract class SafetyWordRecorderState {
  const SafetyWordRecorderState();
}

class SafetyWordRecorderInitial extends SafetyWordRecorderState {
  const SafetyWordRecorderInitial();
}

class SafetyWordRecorderCheckingModel extends SafetyWordRecorderState {
  const SafetyWordRecorderCheckingModel();
}

class SafetyWordRecorderModelReady extends SafetyWordRecorderState {
  final bool isReady;

  const SafetyWordRecorderModelReady({required this.isReady});
}

class SafetyWordRecorderRecording extends SafetyWordRecorderState {
  final String category;
  final int countdown;

  const SafetyWordRecorderRecording({
    required this.category,
    required this.countdown,
  });
}

class SafetyWordRecorderProcessing extends SafetyWordRecorderState {
  final String category;

  const SafetyWordRecorderProcessing({required this.category});
}

class SafetyWordRecorderDone extends SafetyWordRecorderState {
  final String category;
  final String recognizedText;
  final String audioPath;

  const SafetyWordRecorderDone({
    required this.category,
    required this.recognizedText,
    required this.audioPath,
  });
}

class SafetyWordRecorderSaving extends SafetyWordRecorderState {
  const SafetyWordRecorderSaving();
}

class SafetyWordRecorderSaved extends SafetyWordRecorderState {
  const SafetyWordRecorderSaved();
}

class SafetyWordRecorderError extends SafetyWordRecorderState {
  final String message;

  const SafetyWordRecorderError(this.message);
}
