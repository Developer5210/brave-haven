// lib/features/wake_words/presentation/cubits/wake_word_manager/wake_word_manager_cubit.dart

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' as ja;

import '../../../domain/usecases/download/download_wake_word_media_usecase.dart';
import '../../../domain/usecases/local/delete_wake_word_usecase.dart';
import '../../../domain/usecases/local/get_all_wake_words_usecase.dart';
import 'wake_word_manager_state.dart';

class WakeWordManagerCubit extends Cubit<WakeWordManagerState> {
  final GetAllWakeWordsUseCase getAllWakeWords;
  final DeleteWakeWordUseCase deleteWakeWord;
  final DownloadWakeWordMediaUseCase downloadMedia;

  late final ja.AudioPlayer _audioPlayer;

  WakeWordManagerCubit({
    required this.getAllWakeWords,
    required this.deleteWakeWord,
    required this.downloadMedia,
  }) : super(const WakeWordManagerInitial()) {
    _audioPlayer = ja.AudioPlayer();

    // Listen to player state changes to update UI
    _audioPlayer.playerStateStream.listen((playerState) {
      debugPrint(
        '📊 WakeWordManagerCubit: Player state - ${playerState.processingState}, playing: ${playerState.playing}',
      );

      final currentState = state;
      if (currentState is! WakeWordManagerLoaded) return;

      // Clear playing state when audio stops or completes
      if (currentState.playingWakeWordId != null) {
        final shouldClearState =
            !playerState.playing ||
            playerState.processingState == ja.ProcessingState.completed;

        if (shouldClearState) {
          debugPrint('   Audio stopped/completed, clearing playing state');
          emit(currentState.copyWith(clearPlaying: true));
        }
      }
    });
  }

  /// Load all wake words from the database
  Future<void> loadWakeWords() async {
    emit(const WakeWordManagerLoading());

    final result = await getAllWakeWords(param: null);

    result.fold(
      (failure) => emit(WakeWordManagerError(failure.message)),
      (wakeWords) => emit(WakeWordManagerLoaded(wakeWords: wakeWords)),
    );
  }

  /// Refresh the wake words list
  Future<void> refreshWakeWords() async {
    await loadWakeWords();
  }

  /// Delete a wake word
  Future<void> deleteWakeWordById(String wakeWordId) async {
    final currentState = state;
    if (currentState is! WakeWordManagerLoaded) return;

    // Stop playback if this wake word is playing
    if (currentState.playingWakeWordId == wakeWordId) {
      await stopPlayback();
    }

    final result = await deleteWakeWord(param: wakeWordId);

    if (result == null) {
      // Success - reload the list
      await loadWakeWords();
    } else {
      // Error
      emit(WakeWordManagerError(result.message));
      // Restore previous state
      emit(currentState);
    }
  }

  /// Play audio for a wake word
  Future<void> playAudio(String wakeWordId, String? audioPath) async {
    debugPrint('🎵 WakeWordManagerCubit: playAudio called');
    debugPrint('   wakeWordId: $wakeWordId');
    debugPrint('   audioPath: $audioPath');

    final currentState = state;
    if (currentState is! WakeWordManagerLoaded) return;

    try {
      // Check if audio path exists and file is available
      if (audioPath == null || audioPath.isEmpty) {
        debugPrint('   ❌ No audio path provided');
        emit(
          const WakeWordManagerError(
            'Audio file not available. Please download first.',
          ),
        );
        emit(currentState);
        return;
      }

      debugPrint('   📂 Checking file existence...');
      final file = File(audioPath);
      final exists = await file.exists();

      debugPrint('   File exists: $exists');

      if (!exists) {
        debugPrint('   ❌ File not found at path');
        emit(
          const WakeWordManagerError(
            'Audio file not found. Please download again.',
          ),
        );
        emit(currentState);
        return;
      }

      final fileSize = await file.length();
      debugPrint(
        '   File size: $fileSize bytes (${(fileSize / 1024).toStringAsFixed(2)} KB)',
      );

      // If already playing this wake word, toggle pause/play
      if (currentState.playingWakeWordId == wakeWordId) {
        debugPrint('   ℹ️ Same wake word, checking player state');
        if (_audioPlayer.playing) {
          debugPrint('   ⏸️ Pausing playback');
          await _audioPlayer.pause();
          // State will update via playerStateStream listener
        } else {
          debugPrint('   ▶️ Resuming playback');
          await _audioPlayer.play();
          // State will update via playerStateStream listener
        }
        return;
      }

      // Stop any current playback
      debugPrint('   ⏹️ Stopping previous playback');
      await _audioPlayer.stop();

      debugPrint('   ℹ️ Audio session configured by native code');

      // Start new playback
      debugPrint('   📄 Setting file path: $audioPath');
      await _audioPlayer.setFilePath(audioPath);

      // Update state to show this wake word is now playing
      emit(currentState.copyWith(playingWakeWordId: wakeWordId));

      debugPrint('   ▶️ Starting playback...');
      await _audioPlayer.play();

      debugPrint('   ✅ Playback started successfully');
    } catch (e, stackTrace) {
      debugPrint('   ❌ Playback error: $e');
      debugPrint('   Stack trace: $stackTrace');

      emit(WakeWordManagerError('Playback error: $e'));
      emit(currentState);
    }
  }

  /// Stop current playback
  Future<void> stopPlayback() async {
    debugPrint('⏹️ WakeWordManagerCubit: Stopping playback');
    try {
      await _audioPlayer.stop();
      // State will be cleared by playerStateStream listener
    } catch (e) {
      debugPrint('   ⚠️ Error stopping playback: $e');
    }
  }

  /// Download media for a wake word
  Future<void> downloadWakeWordMedia(String wakeWordId, String audioUrl) async {
    final currentState = state;
    if (currentState is! WakeWordManagerLoaded) return;

    // Set downloading state
    emit(currentState.copyWith(downloadingWakeWordId: wakeWordId));

    final result = await downloadMedia(
      param: DownloadMediaParams(wakeWordId: wakeWordId, audioUrl: audioUrl),
    );

    result.fold(
      (failure) {
        emit(WakeWordManagerError(failure.message));
        emit(currentState.copyWith(clearDownloading: true));
      },
      (localPath) async {
        // Success - reload to get updated path
        await loadWakeWords();
      },
    );
  }

  /// Check if media is available locally
  bool isMediaAvailable(String? audioPath) {
    if (audioPath == null || audioPath.isEmpty) return false;
    if (audioPath.startsWith('http')) return false;
    return File(audioPath).existsSync();
  }

  @override
  Future<void> close() {
    _audioPlayer.dispose();
    return super.close();
  }
}
