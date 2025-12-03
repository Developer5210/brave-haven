//

import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/service_locator.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/safety_datasource.dart';

// ========== Download Media Params ==========
class DownloadMediaParams {
  final String safetyWordId;
  final String audioUrl;

  DownloadMediaParams({required this.safetyWordId, required this.audioUrl});
}

// ========== Download Media Use Case ==========
class DownloadSafetyWordMediaUseCase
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
      final localDir = Directory('${appDir.path}/safety_words');

      // Create directory if doesn't exist
      if (!await localDir.exists()) {
        await localDir.create(recursive: true);
      }

      // Generate local file path
      final fileName = '${param.safetyWordId}.mp3';
      final localPath = '${localDir.path}/$fileName';
      final localFile = File(localPath);

      // Download file
      await ref.writeToFile(localFile);

      // Update database with local path
      final datasource = sl<SafetyWordsDatasource>();

      // Get current safety word
      final allSafetyWords = await datasource.getAllSafetyWords();

      await allSafetyWords.fold((failure) async => Left(failure), (
        safetyWords,
      ) async {
        final safetyWord = safetyWords.firstWhere(
          (w) => w.safetyWordId == param.safetyWordId,
        );

        // Update with local path
        final updated = safetyWord.copyWith(audioPath: localPath);

        await datasource.saveSafetyWord(updated);
      });

      return Right(localPath);
    } on FirebaseException catch (e) {
      return Left(NetworkFailure('Download failed: ${e.message}'));
    } catch (e) {
      return Left(ServerFailure('Download failed: $e'));
    }
  }
}
