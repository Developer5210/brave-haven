// lib/features/wake_words/domain/usecases/download/download_wake_word_media_usecase.dart

import 'dart:io';

import 'package:app/core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/service_locator.dart';
import '../../../data/datasources/wake_word_local_datasource.dart';

// ========== Download Media Params ==========
class DownloadMediaParams {
  final String wakeWordId;
  final String audioUrl;

  DownloadMediaParams({required this.wakeWordId, required this.audioUrl});
}

// ========== Download Media Use Case ==========
class DownloadWakeWordMediaUseCase
    implements MyUseCase<Either<Failure, String>, DownloadMediaParams> {
  @override
  Future<Either<Failure, String>> call({
    required DownloadMediaParams param,
  }) async {
    try {
      // Get file from Firebase Storage
      final ref = FirebaseStorage.instance.refFromURL(param.audioUrl);

      // Get app documents directory
      final appDir = await getApplicationDocumentsDirectory();
      final localDir = Directory('${appDir.path}/wake_words');

      // Create directory if doesn't exist
      if (!await localDir.exists()) {
        await localDir.create(recursive: true);
      }

      // Generate local file path
      final fileName = '${param.wakeWordId}.mp3';
      final localPath = '${localDir.path}/$fileName';
      final localFile = File(localPath);

      // Download file
      await ref.writeToFile(localFile);

      // Update database with local path
      final datasource = sl<WakeWordLocalDatasource>();

      // Get current wake word
      final allWakeWords = await datasource.getAll();

      await allWakeWords.fold((failure) async => Left(failure), (
        wakeWords,
      ) async {
        final wakeWord = wakeWords.firstWhere(
          (w) => w.wakeWordId == param.wakeWordId,
        );

        // Update with local path
        final updated = wakeWord.copyWith(audioPath: localPath);

        await datasource.save(updated);
      });

      return Right(localPath);
    } on FirebaseException catch (e) {
      return Left(NetworkFailure('Download failed: ${e.message}'));
    } catch (e) {
      return Left(ServerFailure('Download failed: $e'));
    }
  }
}
