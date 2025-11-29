// lib/features/wake_words/presentation/cubits/wake_word_manager/wake_word_manager_state.dart

import '../../../domain/entities/wake_word_entity.dart';

abstract class WakeWordManagerState {
  const WakeWordManagerState();
}

class WakeWordManagerInitial extends WakeWordManagerState {
  const WakeWordManagerInitial();
}

class WakeWordManagerLoading extends WakeWordManagerState {
  const WakeWordManagerLoading();
}

class WakeWordManagerLoaded extends WakeWordManagerState {
  final List<WakeWordEntity> wakeWords;
  final String? playingWakeWordId;
  final String? downloadingWakeWordId;
  final Map<String, double> downloadProgress;

  const WakeWordManagerLoaded({
    required this.wakeWords,
    this.playingWakeWordId,
    this.downloadingWakeWordId,
    this.downloadProgress = const {},
  });

  /// Group wake words by category
  Map<String, List<WakeWordEntity>> get groupedByCategory {
    final Map<String, List<WakeWordEntity>> grouped = {};
    for (final wakeWord in wakeWords) {
      grouped.putIfAbsent(wakeWord.category, () => []).add(wakeWord);
    }
    return grouped;
  }

  /// Get SOS wake words
  List<WakeWordEntity> get sosWakeWords =>
      wakeWords.where((w) => w.category == 'sos').toList();

  /// Get evidence wake words
  List<WakeWordEntity> get evidenceWakeWords =>
      wakeWords.where((w) => w.category == 'evidence').toList();

  WakeWordManagerLoaded copyWith({
    List<WakeWordEntity>? wakeWords,
    String? playingWakeWordId,
    String? downloadingWakeWordId,
    Map<String, double>? downloadProgress,
    bool clearPlaying = false,
    bool clearDownloading = false,
  }) {
    return WakeWordManagerLoaded(
      wakeWords: wakeWords ?? this.wakeWords,
      playingWakeWordId: clearPlaying
          ? null
          : (playingWakeWordId ?? this.playingWakeWordId),
      downloadingWakeWordId: clearDownloading
          ? null
          : (downloadingWakeWordId ?? this.downloadingWakeWordId),
      downloadProgress: downloadProgress ?? this.downloadProgress,
    );
  }
}

class WakeWordManagerError extends WakeWordManagerState {
  final String message;

  const WakeWordManagerError(this.message);
}
