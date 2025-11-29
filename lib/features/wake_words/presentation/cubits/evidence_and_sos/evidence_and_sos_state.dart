// lib/features/wake_words/presentation/cubits/evidence_and_sos/evidence_and_sos_state.dart

import '../../../domain/entities/evidence_entity.dart';
import '../../../domain/entities/recording_status_entity.dart';
import '../../../domain/entities/sos_entity.dart';

abstract class EvidenceAndSosState {
  const EvidenceAndSosState();
}

class EvidenceAndSosInitial extends EvidenceAndSosState {
  const EvidenceAndSosInitial();
}

class EvidenceAndSosLoading extends EvidenceAndSosState {
  const EvidenceAndSosLoading();
}

class EvidenceAndSosLoaded extends EvidenceAndSosState {
  final List<EvidenceEntity> evidence;
  final List<SosEntity> sos;
  final RecordingStatusEntity? recordingStatus;
  final String? playingAudioPath;
  final Map<String, double> downloadProgress;
  final Map<String, bool> downloadingAudios;
  final Map<String, int> audioPositions; // Track position for each audio
  final Map<String, int> audioDurations; // Track duration for each audio

  const EvidenceAndSosLoaded({
    required this.evidence,
    required this.sos,
    this.recordingStatus,
    this.playingAudioPath,
    this.downloadProgress = const {},
    this.downloadingAudios = const {},
    this.audioPositions = const {},
    this.audioDurations = const {},
  });

  // Combined timeline sorted by date
  List<TimelineItem> get timeline {
    final items = <TimelineItem>[];

    for (final e in evidence) {
      items.add(
        TimelineItem(
          type: TimelineType.evidence,
          timestamp: e.lastModifiedAt,
          evidenceData: e,
        ),
      );
    }

    for (final s in sos) {
      items.add(
        TimelineItem(
          type: TimelineType.sos,
          timestamp: s.lastModifiedAt,
          sosData: s,
        ),
      );
    }

    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  EvidenceAndSosLoaded copyWith({
    List<EvidenceEntity>? evidence,
    List<SosEntity>? sos,
    RecordingStatusEntity? recordingStatus,
    String? playingAudioPath,
    Map<String, double>? downloadProgress,
    Map<String, bool>? downloadingAudios,
    Map<String, int>? audioPositions,
    Map<String, int>? audioDurations,
    bool clearPlaying = false,
    bool clearRecording = false,
  }) {
    return EvidenceAndSosLoaded(
      evidence: evidence ?? this.evidence,
      sos: sos ?? this.sos,
      recordingStatus: clearRecording
          ? null
          : (recordingStatus ?? this.recordingStatus),
      playingAudioPath: clearPlaying
          ? null
          : (playingAudioPath ?? this.playingAudioPath),
      downloadProgress: downloadProgress ?? this.downloadProgress,
      downloadingAudios: downloadingAudios ?? this.downloadingAudios,
      audioPositions: audioPositions ?? this.audioPositions,
      audioDurations: audioDurations ?? this.audioDurations,
    );
  }
}

class EvidenceAndSosError extends EvidenceAndSosState {
  final String message;

  const EvidenceAndSosError(this.message);
}

// Helper classes
enum TimelineType { evidence, sos }

class TimelineItem {
  final TimelineType type;
  final DateTime timestamp;
  final EvidenceEntity? evidenceData;
  final SosEntity? sosData;

  TimelineItem({
    required this.type,
    required this.timestamp,
    this.evidenceData,
    this.sosData,
  });
}
