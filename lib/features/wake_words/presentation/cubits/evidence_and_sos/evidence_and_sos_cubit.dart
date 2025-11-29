// lib/features/wake_words/presentation/cubits/evidence_and_sos/evidence_and_sos_cubit.dart

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:app/core/usecases/usecase.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' as ja;

import '../../../domain/entities/recording_status_entity.dart';
import '../../../domain/usecases/download/download_evidence_audio_usecase.dart';
import '../../../domain/usecases/evidence_and_sos/delete_evidence_usecase.dart';
import '../../../domain/usecases/evidence_and_sos/delete_sos_usecase.dart';
import '../../../domain/usecases/evidence_and_sos/get_all_evidence_usecase.dart';
import '../../../domain/usecases/evidence_and_sos/get_all_sos_usecase.dart';
import '../../../domain/usecases/evidence_and_sos/get_recording_status_usecase.dart';
import '../../../domain/usecases/evidence_and_sos/save_recording_usecase.dart';
import 'evidence_and_sos_state.dart';

class EvidenceAndSosCubit extends Cubit<EvidenceAndSosState> {
  final GetAllEvidenceUseCase getAllEvidence;
  final GetAllSosUseCase getAllSos;
  final DeleteEvidenceUseCase deleteEvidence;
  final DeleteSosUseCase deleteSos;
  final GetRecordingStatusUseCase getRecordingStatus;
  final SaveRecordingUseCase stopAndSaveRecording;
  final DownloadEvidenceAudioUseCase downloadEvidenceAudio;

  late final ja.AudioPlayer _audioPlayer;
  StreamSubscription<Duration>? _positionSubscription;

  // Timer for updating recording duration
  Timer? _recordingTimer;
  DateTime? _recordingStartTime;

  EvidenceAndSosCubit({
    required this.getAllEvidence,
    required this.getAllSos,
    required this.deleteEvidence,
    required this.deleteSos,
    required this.getRecordingStatus,
    required this.stopAndSaveRecording,
    required this.downloadEvidenceAudio,
  }) : super(const EvidenceAndSosInitial()) {
    debugPrint('📱 EvidenceAndSosCubit: Initializing audio player');
    _audioPlayer = ja.AudioPlayer();

    // Listen to player state changes
    _audioPlayer.playerStateStream.listen((playerState) {
      debugPrint(
        '📱 EvidenceAndSosCubit: Player state changed - processingState: ${playerState.processingState}, playing: ${playerState.playing}',
      );

      final currentState = state;
      if (currentState is! EvidenceAndSosLoaded) return;

      // Clear playing state when audio stops or completes
      if (currentState.playingAudioPath != null) {
        final shouldClearState =
            !playerState.playing ||
            playerState.processingState == ja.ProcessingState.completed;

        if (shouldClearState) {
          debugPrint('   Audio stopped/completed, clearing playing state');
          _positionSubscription?.cancel();
          emit(currentState.copyWith(clearPlaying: true));
        }
      }
    });
  }

  Future<void> initialize() async {
    debugPrint('📱 EvidenceAndSosCubit: Initialize called');
    await loadAll();
  }

  Future<void> loadAll() async {
    debugPrint('📱 EvidenceAndSosCubit: Loading all evidence and SOS');
    emit(const EvidenceAndSosLoading());

    final evidenceResult = await getAllEvidence(param: null);
    final sosResult = await getAllSos(param: null);
    final recordingStatusResult = await getRecordingStatus(param: null);

    evidenceResult.fold(
      (failure) {
        emit(EvidenceAndSosError(failure.message));
      },
      (evidenceList) {
        debugPrint(
          '✅ EvidenceAndSosCubit: Loaded ${evidenceList.length} evidence items',
        );

        // Debug: Print evidence paths
        for (var i = 0; i < evidenceList.length; i++) {
          debugPrint(
            '   Evidence $i: path=${evidenceList[i].recordingPath}, url=${evidenceList[i].recordingUrl}',
          );
        }

        sosResult.fold(
          (failure) {
            emit(EvidenceAndSosError(failure.message));
          },
          (sosList) {
            debugPrint(
              '✅ EvidenceAndSosCubit: Loaded ${sosList.length} SOS items',
            );

            final recordingStatus = recordingStatusResult.fold(
              (failure) => null,
              (status) => status,
            );

            // Read durations for all evidence files
            final durations = <String, int>{};
            for (final evidence in evidenceList) {
              if (evidence.recordingPath != null) {
                final duration = _readWavDuration(evidence.recordingPath!);
                if (duration > 0) {
                  durations[evidence.recordingPath!] = duration;
                }
              }
            }

            emit(
              EvidenceAndSosLoaded(
                evidence: evidenceList,
                sos: sosList,
                recordingStatus: recordingStatus,
                audioDurations: durations,
              ),
            );

            // Start or stop timer based on recording status
            _manageRecordingTimer(recordingStatus);
          },
        );
      },
    );
  }

  void _manageRecordingTimer(RecordingStatusEntity? recordingStatus) {
    // Cancel existing timer
    _recordingTimer?.cancel();
    _recordingTimer = null;

    if (recordingStatus != null && recordingStatus.active) {
      debugPrint('⏱️ Starting recording duration timer');

      // Calculate start time based on elapsed milliseconds
      _recordingStartTime = DateTime.now().subtract(
        Duration(milliseconds: recordingStatus.elapsedMs),
      );

      // Update every second
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        _updateRecordingDuration();
      });
    } else {
      debugPrint('ℹ️ No active recording, timer not started');
      _recordingStartTime = null;
    }
  }

  void _updateRecordingDuration() {
    final currentState = state;
    if (currentState is! EvidenceAndSosLoaded) return;

    final recordingStatus = currentState.recordingStatus;
    if (recordingStatus == null || !recordingStatus.active) {
      _recordingTimer?.cancel();
      _recordingTimer = null;
      return;
    }

    if (_recordingStartTime == null) return;

    // Calculate elapsed time
    final elapsed = DateTime.now().difference(_recordingStartTime!);
    final elapsedMs = elapsed.inMilliseconds;

    // Create updated recording status with new elapsed time
    final updatedStatus = RecordingStatusEntity(
      active: recordingStatus.active,
      elapsedMs: elapsedMs,
      wakeWord: recordingStatus.wakeWord,
      category: recordingStatus.category,
      startedAt: recordingStatus.startedAt,
      filePath: recordingStatus.filePath,
      profileId: recordingStatus.profileId,
    );

    // Emit updated state
    emit(currentState.copyWith(recordingStatus: updatedStatus));
  }

  Future<void> refresh() async {
    await loadAll();
  }

  Future<void> deleteEvidenceById(String evidenceId) async {
    final currentState = state;
    if (currentState is! EvidenceAndSosLoaded) return;

    // Stop playback if this evidence is playing
    final evidence = currentState.evidence.firstWhere(
      (e) => e.evidenceId == evidenceId,
      orElse: () => currentState.evidence.first,
    );

    if (currentState.playingAudioPath == evidence.recordingPath) {
      await _audioPlayer.stop();
    }

    final result = await deleteEvidence(param: evidenceId);

    if (result == null) {
      await loadAll();
    } else {
      emit(EvidenceAndSosError(result.message));
      emit(currentState);
    }
  }

  Future<void> deleteSosById(String sosId) async {
    final currentState = state;
    if (currentState is! EvidenceAndSosLoaded) return;

    final result = await deleteSos(param: sosId);

    if (result == null) {
      await loadAll();
    } else {
      emit(EvidenceAndSosError(result.message));
      emit(currentState);
    }
  }

  Future<void> saveCurrentRecording() async {
    debugPrint('💾 EvidenceAndSosCubit: Saving current recording');

    // Stop the timer immediately
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingStartTime = null;

    final result = await stopAndSaveRecording(param: NoParams());
    if (result == null) {
      debugPrint('   ✅ Recording saved successfully');
      // Reload to show the new evidence
      loadAll();
    } else {
      emit(EvidenceAndSosError(result.message));
    }
  }

  // ✅ NEW: Main playAudio with download support
  Future<void> playAudio(
    String? audioPath,
    String? audioUrl,
    String evidenceId,
  ) async {
    debugPrint('🎵 EvidenceAndSosCubit: playAudio called');
    debugPrint('   audioPath: $audioPath');
    debugPrint('   audioUrl: $audioUrl');
    debugPrint('   evidenceId: $evidenceId');

    final currentState = state;
    if (currentState is! EvidenceAndSosLoaded) return;

    try {
      // Check if local file exists
      bool localFileExists = false;
      if (audioPath != null && audioPath.isNotEmpty) {
        debugPrint('   📂 Checking local file...');
        final file = File(audioPath);
        localFileExists = await file.exists();
        debugPrint('   File exists: $localFileExists');

        if (localFileExists) {
          final fileSize = await file.length();
          debugPrint('   File size: $fileSize bytes');
          await _playLocalFile(audioPath, currentState);
          return;
        }
      }

      // ✅ If no local file, download from URL
      if (!localFileExists && audioUrl != null && audioUrl.isNotEmpty) {
        debugPrint('   🌐 Local file not found, downloading from URL...');
        await _downloadAndPlay(evidenceId, audioUrl, currentState);
        return;
      }

      // No audio available
      debugPrint('   ❌ No audio available (no path and no URL)');
      emit(const EvidenceAndSosError('Audio file not available'));
      emit(currentState);
    } catch (e, stackTrace) {
      debugPrint('   ❌ Playback error: $e');
      debugPrint('   Stack trace: $stackTrace');
      emit(EvidenceAndSosError('Playback error: $e'));
      emit(currentState);
    }
  }

  // ✅ NEW: Download and play evidence audio
  Future<void> _downloadAndPlay(
    String evidenceId,
    String audioUrl,
    EvidenceAndSosLoaded currentState,
  ) async {
    debugPrint('📥 EvidenceAndSosCubit: _downloadAndPlay called');
    debugPrint('   evidenceId: $evidenceId');
    debugPrint('   audioUrl: $audioUrl');

    try {
      // Set downloading state
      final newDownloading = Map<String, bool>.from(
        currentState.downloadingAudios,
      );
      newDownloading[evidenceId] = true;

      final newProgress = Map<String, double>.from(
        currentState.downloadProgress,
      );
      newProgress[evidenceId] = 0.0;

      emit(
        currentState.copyWith(
          downloadingAudios: newDownloading,
          downloadProgress: newProgress,
        ),
      );

      // Call download use case
      final result = await downloadEvidenceAudio(
        param: DownloadEvidenceAudioParams(
          evidenceId: evidenceId,
          audioUrl: audioUrl,
        ),
      );

      result.fold(
        // ❌ Download failed
        (failure) {
          debugPrint('   ❌ Download failed: ${failure.message}');

          // Clear downloading state
          final clearedDownloading = Map<String, bool>.from(
            currentState.downloadingAudios,
          );
          clearedDownloading.remove(evidenceId);

          final clearedProgress = Map<String, double>.from(
            currentState.downloadProgress,
          );
          clearedProgress.remove(evidenceId);

          emit(
            currentState.copyWith(
              downloadingAudios: clearedDownloading,
              downloadProgress: clearedProgress,
            ),
          );

          emit(EvidenceAndSosError('Download failed: ${failure.message}'));
          emit(currentState);
        },
        // ✅ Download succeeded
        (response) async {
          debugPrint('   ✅ Download succeeded: ${response.localPath}');

          // Clear downloading state
          final clearedDownloading = Map<String, bool>.from(
            currentState.downloadingAudios,
          );
          clearedDownloading.remove(evidenceId);

          final clearedProgress = Map<String, double>.from(
            currentState.downloadProgress,
          );
          clearedProgress.remove(evidenceId);

          emit(
            currentState.copyWith(
              downloadingAudios: clearedDownloading,
              downloadProgress: clearedProgress,
            ),
          );

          // Reload evidence list to get updated path
          await loadAll();

          // Now play the downloaded file
          final updatedState = state;
          if (updatedState is EvidenceAndSosLoaded) {
            debugPrint('   ▶️ Playing downloaded file...');
            await _playLocalFile(response.localPath, updatedState);
          }
        },
      );
    } catch (e, stackTrace) {
      debugPrint('   ❌ Error in _downloadAndPlay: $e');
      debugPrint('   Stack trace: $stackTrace');

      // Clear downloading state
      final clearedDownloading = Map<String, bool>.from(
        currentState.downloadingAudios,
      );
      clearedDownloading.remove(evidenceId);

      final clearedProgress = Map<String, double>.from(
        currentState.downloadProgress,
      );
      clearedProgress.remove(evidenceId);

      emit(
        currentState.copyWith(
          downloadingAudios: clearedDownloading,
          downloadProgress: clearedProgress,
        ),
      );

      emit(EvidenceAndSosError('Download error: $e'));
      emit(currentState);
    }
  }

  Future<void> _playLocalFile(
    String path,
    EvidenceAndSosLoaded currentState,
  ) async {
    debugPrint('▶️ EvidenceAndSosCubit: _playLocalFile called');
    debugPrint('   path: $path');

    try {
      // If same file is playing, toggle pause/play
      if (currentState.playingAudioPath == path) {
        debugPrint('   ⏯️ Same file, checking player state');
        if (_audioPlayer.playing) {
          debugPrint('   ⏸️ Pausing');
          await _audioPlayer.pause();
          // State will update via playerStateStream listener
        } else {
          debugPrint('   ▶️ Resuming');
          await _audioPlayer.play();
          // State will update via playerStateStream listener
        }
        return;
      }

      // Stop previous playback
      debugPrint('   ⏹️ Stopping previous playback');
      await _audioPlayer.stop();
      _positionSubscription?.cancel();

      debugPrint('   ℹ️ Audio session configured by native code');

      // Load new file
      debugPrint('   📄 Setting file path: $path');
      await _audioPlayer.setFilePath(path);

      // Wait for duration to be available
      debugPrint('   ⏳ Waiting 200ms...');
      await Future.delayed(const Duration(milliseconds: 200));

      final duration = _audioPlayer.duration;
      debugPrint('   ⏱️ Audio duration: $duration');

      // Update state with duration and set as playing
      if (duration != null) {
        final newDurations = Map<String, int>.from(currentState.audioDurations);
        newDurations[path] = duration.inMilliseconds;

        debugPrint('   ✅ Updated durations map');

        emit(
          currentState.copyWith(
            playingAudioPath: path,
            audioDurations: newDurations,
          ),
        );
      } else {
        emit(currentState.copyWith(playingAudioPath: path));
      }

      // Start position tracking
      _positionSubscription = _audioPlayer.positionStream.listen((position) {
        final currentState = state;
        if (currentState is EvidenceAndSosLoaded) {
          final newPositions = Map<String, int>.from(
            currentState.audioPositions,
          );
          newPositions[path] = position.inMilliseconds;

          emit(currentState.copyWith(audioPositions: newPositions));
        }
      });

      // Start playback
      debugPrint('   ▶️ Starting playback...');
      await _audioPlayer.play();

      debugPrint('   ✅ Playback started successfully');
    } catch (e, stackTrace) {
      debugPrint('   ❌ Error in _playLocalFile: $e');
      debugPrint('   Stack trace: $stackTrace');
      rethrow;
    }
  }

  void seekAudio(String path, double dx, BuildContext context) {
    final currentState = state;
    if (currentState is! EvidenceAndSosLoaded) return;

    final duration = currentState.audioDurations[path];
    if (duration == null) return;

    // Calculate position based on gesture
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final width = renderBox.size.width;
    final percentage = (dx / width).clamp(0.0, 1.0);
    final newPosition = Duration(milliseconds: (duration * percentage).toInt());

    _audioPlayer.seek(newPosition);
  }

  int _readWavDuration(String path) {
    debugPrint('📊 EvidenceAndSosCubit: Reading duration for $path');

    try {
      final file = File(path);

      debugPrint('📄 EvidenceAndSosCubit: Checking file - $path');

      if (!file.existsSync()) {
        debugPrint('   File does not exist');
        return 0;
      }

      final fileSize = file.lengthSync();
      debugPrint('   File exists: true');
      debugPrint(
        '   File size: $fileSize bytes (${(fileSize / 1024).toStringAsFixed(2)} KB)',
      );

      final extension = path.toLowerCase().split('.').last;
      debugPrint('   File extension: .$extension');

      if (extension != 'wav') {
        debugPrint('   ⚠️ Not a WAV file, skipping header read');
        return 0;
      }

      final bytes = file.readAsBytesSync();

      if (bytes.length < 44) {
        debugPrint('   ⚠️ File too small to contain valid WAV header');
        return 0;
      }

      final riff = String.fromCharCodes(bytes.sublist(0, 4));
      if (riff != 'RIFF') {
        debugPrint('   ⚠️ Not a valid WAV file (missing RIFF header)');
        return 0;
      }

      final wave = String.fromCharCodes(bytes.sublist(8, 12));
      if (wave != 'WAVE') {
        debugPrint('   ⚠️ Not a valid WAV file (missing WAVE format)');
        return 0;
      }

      final sampleRate = ByteData.sublistView(
        Uint8List.fromList(bytes.sublist(24, 28)),
      ).getUint32(0, Endian.little);

      final byteRate = ByteData.sublistView(
        Uint8List.fromList(bytes.sublist(28, 32)),
      ).getUint32(0, Endian.little);

      final dataSize = ByteData.sublistView(
        Uint8List.fromList(bytes.sublist(40, 44)),
      ).getUint32(0, Endian.little);

      if (byteRate > 0) {
        final durationSeconds = dataSize / byteRate;
        final durationMs = (durationSeconds * 1000).toInt();

        debugPrint('   Sample rate: $sampleRate Hz');
        debugPrint('   Byte rate: $byteRate bytes/sec');
        debugPrint('   Data size: $dataSize bytes');
        debugPrint(
          '   ✅ Duration: ${durationSeconds.toStringAsFixed(2)}s ($durationMs ms)',
        );

        return durationMs;
      }

      debugPrint('   ⚠️ Invalid byte rate');
      return 0;
    } catch (e, stackTrace) {
      debugPrint('   ❌ Error reading WAV duration: $e');
      debugPrint('   Stack trace: $stackTrace');
      return 0;
    }
  }

  @override
  Future<void> close() {
    _positionSubscription?.cancel();
    _recordingTimer?.cancel(); // Cancel timer on dispose
    _audioPlayer.dispose();
    return super.close();
  }
}
