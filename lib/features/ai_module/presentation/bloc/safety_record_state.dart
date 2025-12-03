// lib/features/safety_module/presentation/cubits/evidence_history/safety_record_state.dart

import '../../../interest_profiles/domain/entities/interest_profile_entity.dart';
import '../../domain/entities/evidence_entity.dart';
import '../../domain/entities/sos_entity.dart';

abstract class EvidenceAndSosHistoryState {
  const EvidenceAndSosHistoryState();
}

class EvidenceHistoryInitial extends EvidenceAndSosHistoryState {
  const EvidenceHistoryInitial();
}

class EvidenceHistoryLoading extends EvidenceAndSosHistoryState {
  const EvidenceHistoryLoading();
}

class EvidenceHistoryLoaded extends EvidenceAndSosHistoryState {
  final List<InterestProfileEntity> profiles;
  final String? selectedProfileId;
  final List<EvidenceEntity> evidence;
  final List<SosEntity> sos;
  final String? playingAudioPath;
  final Map<String, double> downloadProgress;
  final Map<String, bool> downloadingAudios;
  final Map<String, int> audioPositions;
  final Map<String, int> audioDurations;

  const EvidenceHistoryLoaded({
    required this.profiles,
    this.selectedProfileId,
    required this.evidence,
    required this.sos,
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

  EvidenceHistoryLoaded copyWith({
    List<InterestProfileEntity>? profiles,
    String? selectedProfileId,
    List<EvidenceEntity>? evidence,
    List<SosEntity>? sos,
    String? playingAudioPath,
    Map<String, double>? downloadProgress,
    Map<String, bool>? downloadingAudios,
    Map<String, int>? audioPositions,
    Map<String, int>? audioDurations,
    bool clearPlaying = false,
  }) {
    return EvidenceHistoryLoaded(
      profiles: profiles ?? this.profiles,
      selectedProfileId: selectedProfileId ?? this.selectedProfileId,
      evidence: evidence ?? this.evidence,
      sos: sos ?? this.sos,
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

class EvidenceHistoryError extends EvidenceAndSosHistoryState {
  final String message;

  const EvidenceHistoryError(this.message);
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
