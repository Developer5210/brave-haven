import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/jnl_local_datasource.dart';
import '../../data/models/ai_request_model.dart';

// ========== Download Audio Params ==========
class DownloadMessageAudioParams {
  final String messageId;
  final String voiceUrl;

  DownloadMessageAudioParams({required this.messageId, required this.voiceUrl});
}

// ========== Download Message Audio Use Case ==========
class DownloadMessageAudioUseCase
    implements MyUseCase<Either<MyError, String>, DownloadMessageAudioParams> {
  @override
  Future<Either<MyError, String>> call({
    required DownloadMessageAudioParams param,
  }) async {
    try {
      // Get file from Firebase Storage
      final ref = FirebaseStorage.instance.refFromURL(param.voiceUrl);

      // Get app documents directory
      final appDir = await getApplicationDocumentsDirectory();
      final localDir = Directory('${appDir.path}/ai_messages');

      // Create directory if doesn't exist
      if (!await localDir.exists()) {
        await localDir.create(recursive: true);
      }

      // Generate local file path
      final fileName = '${param.messageId}.m4a';
      final localPath = '${localDir.path}/$fileName';
      final localFile = File(localPath);

      // Download file
      await ref.writeToFile(localFile);

      // Update database with local path
      final datasource = sl<AiMessageLocalDatasource>();

      // Get current message
      final messageResult = await datasource.get(param.messageId);

      await messageResult.fold((error) async => Left(error), (message) async {
        // Update request with local voice path
        final updatedRequest = MyAiMsgRequestModel(
          text: message.request?.text,
          voiceUrl: message.request?.voiceUrl,
          voicePath: localPath,
          customRedFlags: message.request?.customRedFlags ?? [],
          customGreenFlags: message.request?.customGreenFlags ?? [],
        );

        final updatedMessage = message.copyWith(request: updatedRequest);
        await datasource.update(updatedMessage);
      });

      return Right(localPath);
    } on FirebaseException catch (e) {
      return Left(MyError('Download failed: ${e.message}'));
    } catch (e) {
      return Left(MyError('Download failed: $e'));
    }
  }
}
