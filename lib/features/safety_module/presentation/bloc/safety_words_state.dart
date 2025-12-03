//

import 'package:app/features/safety_module/domain/entities/safety_word_entity.dart';

abstract class SafetyWordsState {
  const SafetyWordsState();
}

class SafetyWordsInitial extends SafetyWordsState {
  const SafetyWordsInitial();
}

class SafetyWordsLoading extends SafetyWordsState {
  const SafetyWordsLoading();
}

class SafetyWordsLoaded extends SafetyWordsState {
  final List<SafetyWordEntity> safetyWords;
  final String? playingSafetyWordId;
  final String? downloadingSafetyWordId;
  final Map<String, double> downloadProgress;

  const SafetyWordsLoaded({
    required this.safetyWords,
    this.playingSafetyWordId,
    this.downloadingSafetyWordId,
    this.downloadProgress = const {},
  });

  /// Group Safety words by category
  Map<String, List<SafetyWordEntity>> get groupedByCategory {
    final Map<String, List<SafetyWordEntity>> grouped = {};
    for (final safetyWord in safetyWords) {
      grouped.putIfAbsent(safetyWord.category, () => []).add(safetyWord);
    }
    return grouped;
  }

  /// Get SOS Safety words
  List<SafetyWordEntity> get sosSafetyWords =>
      safetyWords.where((w) => w.category == 'sos').toList();

  /// Get evidence Safety words
  List<SafetyWordEntity> get evidenceSafetyWords =>
      safetyWords.where((w) => w.category == 'evidence').toList();

  SafetyWordsLoaded copyWith({
    List<SafetyWordEntity>? safetyWords,
    String? playingSafetyWordId,
    String? downloadingSafetyWordId,
    Map<String, double>? downloadProgress,
    bool clearPlaying = false,
    bool clearDownloading = false,
  }) {
    return SafetyWordsLoaded(
      safetyWords: safetyWords ?? this.safetyWords,
      playingSafetyWordId: clearPlaying
          ? null
          : (playingSafetyWordId ?? this.playingSafetyWordId),
      downloadingSafetyWordId: clearDownloading
          ? null
          : (downloadingSafetyWordId ?? this.downloadingSafetyWordId),
      downloadProgress: downloadProgress ?? this.downloadProgress,
    );
  }
}

class SafetyWordsError extends SafetyWordsState {
  final String message;

  const SafetyWordsError(this.message);
}
