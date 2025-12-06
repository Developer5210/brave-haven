// lib/features/safety_module/presentation/cubits/evidence_history/safety_record_cubit.dart
// FIXED: No more empty state flash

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
    _setupAudioListeners();
  }

  void _setupAudioListeners() {
    // Listen to player state changes
    _audioPlayer.playerStateStream.listen((playerState) {
      final currentState = state;
      if (currentState is! EvidenceHistoryLoaded) return;

      if (currentState.playingAudioPath != null) {
        final isCompleted =
            playerState.processingState == ja.ProcessingState.completed;
        final isNotPlaying = !playerState.playing;

        if (isCompleted) {
          _audioPlayer.seek(Duration.zero);
          _audioPlayer.pause();
          emit(currentState.copyWith(clearPlaying: true));
        } else if (isNotPlaying &&
            playerState.processingState != ja.ProcessingState.buffering) {
          emit(currentState.copyWith(clearPlaying: true));
        }
      }
    });

    // Listen to duration changes
    _audioPlayer.durationStream.listen((duration) {
      final currentState = state;
      if (currentState is! EvidenceHistoryLoaded) return;
      if (currentState.playingAudioPath == null) return;

      final durationMs = duration?.inMilliseconds ?? 0;
      final newDurations = Map<String, int>.from(currentState.audioDurations);
      newDurations[currentState.playingAudioPath!] = durationMs;

      debugPrint(
        '🎵 DURATION UPDATE: ${currentState.playingAudioPath} → $durationMs ms',
      );
      emit(currentState.copyWith(audioDurations: newDurations));
    });

    // Listen to position updates
    _audioPlayer.positionStream.listen((position) {
      final currentState = state;
      if (currentState is! EvidenceHistoryLoaded) return;
      if (currentState.playingAudioPath == null) return;

      final newPositions = Map<String, int>.from(currentState.audioPositions);
      newPositions[currentState.playingAudioPath!] = position.inMilliseconds;

      emit(currentState.copyWith(audioPositions: newPositions));
    });
  }

  /// Initialize for a specific profile - FIXED VERSION
  Future<void> initializeForProfile(String profileId) async {
    emit(const EvidenceHistoryLoading());

    final profilesResult = await getAllInterestProfiles(param: null);

    await profilesResult.fold(
      (failure) async {
        emit(EvidenceHistoryError(failure.message));
      },
      (profiles) async {
        // Load evidence and SOS data FIRST
        final evidenceResult = await getAllEvidence(param: null);
        final sosResult = await getAllSos(param: null);

        // Handle results
        await evidenceResult.fold(
          (failure) async {
            emit(EvidenceHistoryError(failure.message));
          },
          (allEvidence) async {
            await sosResult.fold(
              (failure) async {
                emit(EvidenceHistoryError(failure.message));
              },
              (allSos) async {
                // Filter by profile
                final filteredEvidence = allEvidence
                    .where((e) => e.profileId == profileId)
                    .toList();
                final filteredSos = allSos
                    .where((s) => s.profileId == profileId)
                    .toList();

                // NOW emit with actual data
                emit(
                  EvidenceHistoryLoaded(
                    profiles: profiles,
                    selectedProfileId: profileId,
                    evidence: filteredEvidence,
                    sos: filteredSos,
                    playingAudioPath: null,
                    downloadProgress: const {},
                    downloadingAudios: const {},
                    audioPositions: const {},
                    audioDurations: const {},
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  /// Refresh data for a specific profile
  Future<void> refreshForProfile(String profileId) async {
    final currentState = state;
    if (currentState is! EvidenceHistoryLoaded) return;

    await loadDataForProfile(profileId);
  }

  /// Initialize - load profiles - FIXED VERSION
  Future<void> initialize() async {
    emit(const EvidenceHistoryLoading());

    final profilesResult = await getAllInterestProfiles(param: null);

    await profilesResult.fold(
      (failure) async {
        emit(EvidenceHistoryError(failure.message));
      },
      (profiles) async {
        if (profiles.isEmpty) {
          // No profiles, emit with empty data
          emit(
            EvidenceHistoryLoaded(
              profiles: profiles,
              selectedProfileId: null,
              evidence: const [],
              sos: const [],
              playingAudioPath: null,
              downloadProgress: const {},
              downloadingAudios: const {},
              audioPositions: const {},
              audioDurations: const {},
            ),
          );
          return;
        }

        // Load data for first profile BEFORE emitting
        final firstProfileId = profiles.first.profileId;
        final evidenceResult = await getAllEvidence(param: null);
        final sosResult = await getAllSos(param: null);

        await evidenceResult.fold(
          (failure) async {
            emit(EvidenceHistoryError(failure.message));
          },
          (allEvidence) async {
            await sosResult.fold(
              (failure) async {
                emit(EvidenceHistoryError(failure.message));
              },
              (allSos) async {
                // Filter by first profile
                final filteredEvidence = allEvidence
                    .where((e) => e.profileId == firstProfileId)
                    .toList();
                final filteredSos = allSos
                    .where((s) => s.profileId == firstProfileId)
                    .toList();

                // Emit with actual data
                emit(
                  EvidenceHistoryLoaded(
                    profiles: profiles,
                    selectedProfileId: firstProfileId,
                    evidence: filteredEvidence,
                    sos: filteredSos,
                    playingAudioPath: null,
                    downloadProgress: const {},
                    downloadingAudios: const {},
                    audioPositions: const {},
                    audioDurations: const {},
                  ),
                );
              },
            );
          },
        );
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

  /// Pause currently playing audio
  Future<void> pauseAudio() async {
    try {
      if (_audioPlayer.playing) {
        await _audioPlayer.pause();
      }
    } catch (e) {
      debugPrint('Error pausing audio: $e');
    }
  }

  /// Stop audio completely
  Future<void> stopAudio() async {
    try {
      await _audioPlayer.stop();
      final currentState = state;
      if (currentState is EvidenceHistoryLoaded) {
        emit(currentState.copyWith(clearPlaying: true));
      }
    } catch (e) {
      debugPrint('Error stopping audio: $e');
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

      // Stop current audio and play new one
      await _audioPlayer.stop();

      // Set new audio source
      await _audioPlayer.setFilePath(audioPath);

      // Get duration immediately after setting file
      final duration = _audioPlayer.duration;
      final durationMs = duration?.inMilliseconds ?? 0;

      debugPrint('🎵 PLAYING NEW AUDIO: $audioPath');
      debugPrint('🎵 INITIAL DURATION: $durationMs ms');

      // Update state with new playing path and initial duration
      emit(
        currentState.copyWith(
          playingAudioPath: audioPath,
          audioPositions: {...currentState.audioPositions, audioPath: 0},
          audioDurations: {
            ...currentState.audioDurations,
            audioPath: durationMs,
          },
        ),
      );

      // Start playing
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
    final currentState = state;
    if (currentState is! EvidenceHistoryLoaded) return;
    if (currentState.playingAudioPath != audioPath) return;

    final duration = _audioPlayer.duration;
    if (duration == null || duration.inMilliseconds == 0) return;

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
