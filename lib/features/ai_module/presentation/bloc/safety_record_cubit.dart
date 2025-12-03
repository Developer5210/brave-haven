// lib/features/safety_module/presentation/cubits/evidence_history/safety_record_cubit.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' as ja;

import '../../../interest_profiles/domain/usecases/interest_profile_usecases.dart';
import '../../../safety_module/domain/usecases/download_evidence_audio_usecase.dart';
import '../../domain/usecases/ai_module_local_usecases.dart';
import 'safety_record_state.dart';

class EvidenceAndSosHistoryCubit extends Cubit<EvidenceAndSosHistoryState> {
  final GetAllInterestProfilesUseCase getAllInterestProfiles;
  final GetAllEvidenceUseCase getAllEvidence;
  final GetAllSosUseCase getAllSos;
  final DeleteEvidenceUseCase deleteEvidence;
  final DeleteSosUseCase deleteSos;
  final DownloadEvidenceAudioUseCase downloadAudio;

  late final ja.AudioPlayer _audioPlayer;

  EvidenceAndSosHistoryCubit({
    required this.getAllInterestProfiles,
    required this.getAllEvidence,
    required this.getAllSos,
    required this.deleteEvidence,
    required this.deleteSos,
    required this.downloadAudio,
  }) : super(const EvidenceHistoryInitial()) {
    _audioPlayer = ja.AudioPlayer();

    // Listen to player state
    _audioPlayer.playerStateStream.listen((playerState) {
      final currentState = state;
      if (currentState is! EvidenceHistoryLoaded) return;

      if (currentState.playingAudioPath != null) {
        final shouldClearState =
            !playerState.playing ||
            playerState.processingState == ja.ProcessingState.completed;

        if (shouldClearState) {
          emit(currentState.copyWith(clearPlaying: true));
        }
      }
    });

    // Listen to position updates
    _audioPlayer.positionStream.listen((position) {
      final currentState = state;
      if (currentState is EvidenceHistoryLoaded &&
          currentState.playingAudioPath != null) {
        final newPositions = Map<String, int>.from(currentState.audioPositions);
        newPositions[currentState.playingAudioPath!] = position.inMilliseconds;

        emit(currentState.copyWith(audioPositions: newPositions));
      }
    });

    // Listen to duration
    _audioPlayer.durationStream.listen((duration) {
      final currentState = state;
      if (currentState is EvidenceHistoryLoaded &&
          currentState.playingAudioPath != null &&
          duration != null) {
        final newDurations = Map<String, int>.from(currentState.audioDurations);
        newDurations[currentState.playingAudioPath!] = duration.inMilliseconds;

        emit(currentState.copyWith(audioDurations: newDurations));
      }
    });
  }

  // ADD THESE TWO METHODS TO YOUR EvidenceAndSosHistoryCubit CLASS
  // lib/features/safety_module/presentation/cubits/evidence_history/safety_record_cubit.dart

  /// Initialize for a specific profile (no dropdown needed)
  Future<void> initializeForProfile(String profileId) async {
    emit(const EvidenceHistoryLoading());

    final profilesResult = await getAllInterestProfiles(param: null);

    profilesResult.fold(
      (failure) {
        emit(EvidenceHistoryError(failure.message));
      },
      (profiles) {
        emit(
          EvidenceHistoryLoaded(
            profiles: profiles,
            selectedProfileId: profileId,
            evidence: const [],
            sos: const [],
            playingAudioPath: null,
            downloadProgress: const {},
            downloadingAudios: const {},
            audioPositions: const {},
            audioDurations: const {},
          ),
        );

        // Load data for this specific profile
        loadDataForProfile(profileId);
      },
    );
  }

  /// Refresh data for a specific profile
  Future<void> refreshForProfile(String profileId) async {
    final currentState = state;
    if (currentState is! EvidenceHistoryLoaded) return;

    await loadDataForProfile(profileId);
  }

  /// Initialize - load profiles
  Future<void> initialize() async {
    emit(const EvidenceHistoryLoading());

    final profilesResult = await getAllInterestProfiles(param: null);

    profilesResult.fold(
      (failure) {
        emit(EvidenceHistoryError(failure.message));
      },
      (profiles) {
        emit(
          EvidenceHistoryLoaded(
            profiles: profiles,
            selectedProfileId: profiles.isNotEmpty
                ? profiles.first.profileId
                : null,
            evidence: const [],
            sos: const [],
            playingAudioPath: null,
            downloadProgress: const {},
            downloadingAudios: const {},
            audioPositions: const {},
            audioDurations: const {},
          ),
        );

        // Load data for first profile
        if (profiles.isNotEmpty) {
          loadDataForProfile(profiles.first.profileId);
        }
      },
    );
  }

  /// Update selected profile and load its data
  Future<void> updateSelectedProfile(String? profileId) async {
    final currentState = state;
    if (currentState is! EvidenceHistoryLoaded) return;

    if (profileId == null) return;

    emit(currentState.copyWith(selectedProfileId: profileId));
    await loadDataForProfile(profileId);
  }

  /// Load evidence and SOS data for a specific profile
  Future<void> loadDataForProfile(String profileId) async {
    final currentState = state;
    if (currentState is! EvidenceHistoryLoaded) return;

    // Load all evidence
    final evidenceResult = await getAllEvidence(param: null);

    // Load all SOS
    final sosResult = await getAllSos(param: null);

    // Filter by selected profile
    evidenceResult.fold(
      (failure) {
        emit(EvidenceHistoryError(failure.message));
      },
      (allEvidence) {
        sosResult.fold(
          (failure) {
            emit(EvidenceHistoryError(failure.message));
          },
          (allSos) {
            final filteredEvidence = allEvidence
                .where((e) => e.profileId == profileId)
                .toList();
            final filteredSos = allSos
                .where((s) => s.profileId == profileId)
                .toList();

            emit(
              currentState.copyWith(
                evidence: filteredEvidence,
                sos: filteredSos,
              ),
            );
          },
        );
      },
    );
  }

  /// Refresh current profile data
  Future<void> refresh() async {
    final currentState = state;
    if (currentState is EvidenceHistoryLoaded &&
        currentState.selectedProfileId != null) {
      await loadDataForProfile(currentState.selectedProfileId!);
    }
  }

  /// Delete evidence by ID
  Future<void> deleteEvidenceById(String evidenceId) async {
    final error = await deleteEvidence(param: evidenceId);

    if (error != null) {
      emit(EvidenceHistoryError(error.message));
      await refresh();
    } else {
      await refresh();
    }
  }

  /// Delete SOS by ID
  Future<void> deleteSosById(String sosId) async {
    final error = await deleteSos(param: sosId);

    if (error != null) {
      emit(EvidenceHistoryError(error.message));
      await refresh();
    } else {
      await refresh();
    }
  }

  /// Play/pause audio
  Future<void> playAudio(
    String? audioPath,
    String? audioUrl,
    String evidenceId,
  ) async {
    final currentState = state;
    if (currentState is! EvidenceHistoryLoaded) return;

    try {
      // Check if we need to download
      if (audioPath == null && audioUrl != null) {
        await _downloadAndPlay(evidenceId, audioUrl);
        return;
      }

      if (audioPath == null) {
        emit(const EvidenceHistoryError('No audio available'));
        await refresh();
        return;
      }

      // Check file exists
      final file = File(audioPath);
      if (!await file.exists()) {
        emit(const EvidenceHistoryError('Audio file not found'));
        await refresh();
        return;
      }

      // If same audio, toggle play/pause
      if (currentState.playingAudioPath == audioPath) {
        if (_audioPlayer.playing) {
          await _audioPlayer.pause();
        } else {
          await _audioPlayer.play();
        }
        return;
      }

      // Play new audio
      await _audioPlayer.stop();
      await _audioPlayer.setFilePath(audioPath);
      emit(currentState.copyWith(playingAudioPath: audioPath));
      await _audioPlayer.play();
    } catch (e) {
      emit(EvidenceHistoryError('Playback error: $e'));
      await refresh();
    }
  }

  /// Download audio and start playback
  Future<void> _downloadAndPlay(String evidenceId, String audioUrl) async {
    final currentState = state;
    if (currentState is! EvidenceHistoryLoaded) return;

    // Mark as downloading
    final newDownloading = Map<String, bool>.from(
      currentState.downloadingAudios,
    );
    newDownloading[evidenceId] = true;
    emit(currentState.copyWith(downloadingAudios: newDownloading));

    final result = await downloadAudio(
      param: DownloadEvidenceAudioParams(
        evidenceId: evidenceId,
        audioUrl: audioUrl,
        onProgress: (progress) {
          final state = this.state;
          if (state is EvidenceHistoryLoaded) {
            final newProgress = Map<String, double>.from(
              state.downloadProgress,
            );
            newProgress[evidenceId] = progress;
            emit(state.copyWith(downloadProgress: newProgress));
          }
        },
      ),
    );

    result.fold(
      (failure) {
        final state = this.state;
        if (state is EvidenceHistoryLoaded) {
          final newDownloading = Map<String, bool>.from(
            state.downloadingAudios,
          );
          newDownloading.remove(evidenceId);
          emit(state.copyWith(downloadingAudios: newDownloading));
        }
        emit(EvidenceHistoryError(failure.message));
        refresh();
      },
      (response) async {
        // Download complete - reload and play
        await refresh();

        final state = this.state;
        if (state is EvidenceHistoryLoaded) {
          final evidence = state.evidence.firstWhere(
            (e) => e.evidenceId == evidenceId,
            orElse: () => throw StateError('Evidence not found'),
          );

          await playAudio(response.localPath, null, evidenceId);
        }
      },
    );
  }

  /// Seek audio to position
  Future<void> seekAudio(
    String audioPath,
    double dx,
    BuildContext context,
  ) async {
    if (audioPath != _audioPlayer.audioSource?.toString()) return;

    final duration = _audioPlayer.duration;
    if (duration == null) return;

    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;

    final width = box.size.width;
    final fraction = (dx / width).clamp(0.0, 1.0);
    final position = duration * fraction;

    await _audioPlayer.seek(position);
  }

  @override
  Future<void> close() {
    _audioPlayer.dispose();
    return super.close();
  }
}
