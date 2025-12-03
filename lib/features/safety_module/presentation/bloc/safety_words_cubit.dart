//
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' as ja;

import '../../domain/usecases/download_safety_word_media_usecase.dart';
import '../../domain/usecases/safety_words_and_services_usecases.dart';
import 'safety_words_state.dart';

class SafetyWordsCubit extends Cubit<SafetyWordsState> {
  final GetAllSafetyWordsUseCase getAllSafetyWords;
  final DeleteSafetyWordUseCase deleteSafetyWord;
  final DownloadSafetyWordMediaUseCase downloadMedia;

  late final ja.AudioPlayer _audioPlayer;

  SafetyWordsCubit({
    required this.getAllSafetyWords,
    required this.deleteSafetyWord,
    required this.downloadMedia,
  }) : super(const SafetyWordsInitial()) {
    _audioPlayer = ja.AudioPlayer();

    // Listen to player state changes to update UI
    _audioPlayer.playerStateStream.listen((playerState) {
      final currentState = state;
      if (currentState is! SafetyWordsLoaded) return;

      // Clear playing state when audio stops or completes
      if (currentState.playingSafetyWordId != null) {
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

  /// Load all safety words from the database
  Future<void> loadSafetyWords() async {
    emit(const SafetyWordsLoading());

    final result = await getAllSafetyWords(param: null);

    result.fold(
      (failure) => emit(SafetyWordsError(failure.message)),
      (safetyWords) => emit(SafetyWordsLoaded(safetyWords: safetyWords)),
    );
  }

  /// Refresh the safety words list
  Future<void> refreshSafetyWords() async {
    await loadSafetyWords();
  }

  /// Delete a safety word
  Future<void> deleteSafetyWordById(String safetyWordId) async {
    final currentState = state;
    if (currentState is! SafetyWordsLoaded) return;

    // Stop playback if this safety word is playing
    if (currentState.playingSafetyWordId == safetyWordId) {
      await stopPlayback();
    }

    final result = await deleteSafetyWord(param: safetyWordId);

    if (result == null) {
      // Success - reload the list
      await loadSafetyWords();
    } else {
      // Error
      emit(SafetyWordsError(result.message));
      // Restore previous state
      emit(currentState);
    }
  }

  /// Play audio for a safety word
  Future<void> playAudio(String safetyWordId, String? audioPath) async {
    final currentState = state;
    if (currentState is! SafetyWordsLoaded) return;

    try {
      // Check if audio path exists and file is available
      if (audioPath == null || audioPath.isEmpty) {
        debugPrint('   ❌ No audio path provided');
        emit(
          const SafetyWordsError(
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
          const SafetyWordsError(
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

      // If already playing this safety word, toggle pause/play
      if (currentState.playingSafetyWordId == safetyWordId) {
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

      // Update state to show this safety word is now playing
      emit(currentState.copyWith(playingSafetyWordId: safetyWordId));

      debugPrint('   ▶️ Starting playback...');
      await _audioPlayer.play();

      debugPrint('   ✅ Playback started successfully');
    } catch (e, stackTrace) {
      debugPrint('   ❌ Playback error: $e');
      debugPrint('   Stack trace: $stackTrace');

      emit(SafetyWordsError('Playback error: $e'));
      emit(currentState);
    }
  }

  /// Stop current playback
  Future<void> stopPlayback() async {
    try {
      await _audioPlayer.stop();
      // State will be cleared by playerStateStream listener
    } catch (e) {
      debugPrint('   ⚠️ Error stopping playback: $e');
    }
  }

  /// Download media for a safety word
  Future<void> downloadSafetyWordMedia(
    String safetyWordId,
    String audioUrl,
  ) async {
    final currentState = state;
    if (currentState is! SafetyWordsLoaded) return;

    // Set downloading state
    emit(currentState.copyWith(downloadingSafetyWordId: safetyWordId));

    final result = await downloadMedia(
      param: DownloadMediaParams(
        safetyWordId: safetyWordId,
        audioUrl: audioUrl,
      ),
    );

    result.fold(
      (failure) {
        emit(SafetyWordsError(failure.message));
        emit(currentState.copyWith(clearDownloading: true));
      },
      (localPath) async {
        // Success - reload to get updated path
        await loadSafetyWords();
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
