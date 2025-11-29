// lib/features/wake_words/domain/usecases/download/download_evidence_audio_usecase.dart

import 'dart:io';

import 'package:app/core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/service_locator.dart';
import '../../../data/datasources/wake_word_local_datasource.dart';

// ========== Download Evidence Audio Params ==========
class DownloadEvidenceAudioParams {
  final String evidenceId;
  final String audioUrl;
  final Function(double progress)? onProgress;

  DownloadEvidenceAudioParams({
    required this.evidenceId,
    required this.audioUrl,
    this.onProgress,
  });
}

// ========== Download Evidence Audio Response ==========
class DownloadEvidenceAudioResponse {
  final String localPath;
  final int fileSizeBytes;

  DownloadEvidenceAudioResponse({
    required this.localPath,
    required this.fileSizeBytes,
  });
}

// ========== Download Evidence Audio Use Case ==========
class DownloadEvidenceAudioUseCase
    implements
        MyUseCase<
          Either<Failure, DownloadEvidenceAudioResponse>,
          DownloadEvidenceAudioParams
        > {
  @override
  Future<Either<Failure, DownloadEvidenceAudioResponse>> call({
    required DownloadEvidenceAudioParams param,
  }) async {
    try {
      // Validate URL
      if (param.audioUrl.isEmpty || !param.audioUrl.startsWith('http')) {
        return Left(ValidationFailure('Invalid audio URL'));
      }

      // Get Firebase Storage reference
      final ref = FirebaseStorage.instance.refFromURL(param.audioUrl);

      // Get app documents directory
      final appDir = await getApplicationDocumentsDirectory();
      final localDir = Directory('${appDir.path}/evidence_recordings');

      // Create directory if doesn't exist
      if (!await localDir.exists()) {
        await localDir.create(recursive: true);
      }

      // Extract file extension from URL or default to .wav
      final urlPath = Uri.parse(param.audioUrl).path;
      final extension = urlPath.contains('.')
          ? urlPath.substring(urlPath.lastIndexOf('.'))
          : '.wav';

      // Generate local file path using evidence ID
      final fileName = '${param.evidenceId}$extension';
      final localPath = '${localDir.path}/$fileName';
      final localFile = File(localPath);

      // If file already exists, return it (avoid re-downloading)
      if (await localFile.exists()) {
        final fileSize = await localFile.length();

        // Update database with local path
        final error = await _updateDatabaseWithLocalPath(
          param.evidenceId,
          localPath,
        );

        if (error != null) {
          return Left(error);
        }

        return Right(
          DownloadEvidenceAudioResponse(
            localPath: localPath,
            fileSizeBytes: fileSize,
          ),
        );
      }

      // Download file with progress tracking
      final downloadTask = ref.writeToFile(localFile);

      downloadTask.snapshotEvents.listen((taskSnapshot) {
        if (taskSnapshot.totalBytes > 0) {
          final progress =
              taskSnapshot.bytesTransferred / taskSnapshot.totalBytes;
          param.onProgress?.call(progress);
        }
      });

      await downloadTask;

      // Verify download
      if (!await localFile.exists()) {
        return Left(CacheFailure('Download completed but file not found'));
      }

      final fileSize = await localFile.length();
      if (fileSize == 0) {
        await localFile.delete();
        return Left(CacheFailure('Downloaded file is empty'));
      }

      // Update database with local path
      final error = await _updateDatabaseWithLocalPath(
        param.evidenceId,
        localPath,
      );

      if (error != null) {
        return Left(error);
      }

      return Right(
        DownloadEvidenceAudioResponse(
          localPath: localPath,
          fileSizeBytes: fileSize,
        ),
      );
    } on FirebaseException catch (e) {
      return Left(NetworkFailure('Download failed: ${e.message ?? e.code}'));
    } catch (e) {
      return Left(ServerFailure('Download failed: $e'));
    }
  }

  Future<Failure?> _updateDatabaseWithLocalPath(
    String evidenceId,
    String localPath,
  ) async {
    try {
      return await sl<WakeWordLocalDatasource>().updateEvidenceWithLocalPath(
        evidenceId,
        localPath,
      );
    } catch (e) {
      return CacheFailure('Failed to update database: $e');
    }
  }
}
