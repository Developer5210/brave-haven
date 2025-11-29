import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../../profile/domain/usecases/profile_local_usecases.dart';
import '../../domain/repositories/ai_msg_repository.dart';
import '../datasources/ai_msg_datasource.dart';
import '../models/ai_request_model.dart';
import '../models/ai_response_model.dart';
import '../models/jnl_model.dart';

class AiMessageFunctionRepositoryImpl implements AiMessageFunctionRepository {
  final _fxSource = sl<AiMessageFunctionDatasource>();

  @override
  Future<MyAiMessageRepoModel> analyzeText(
    String text,
    String interestProfileId,
  ) async {
    final trimmed = text.trim();

    // Load user preferences
    final userEither = await sl<MyGetUserUC>()(param: null);
    List<String> redFlags = [];
    List<String> greenFlags = [];

    userEither.fold(
      (err) {
        // User not found or error - continue with empty flags
      },
      (user) {
        redFlags = user.redFlags;
        greenFlags = user.greenFlags;
      },
    );

    // Always create request model first
    final reqModel = MyAiMsgRequestModel(
      text: trimmed,
      voiceUrl: null,
      voicePath: null,
      customRedFlags: redFlags,
      customGreenFlags: greenFlags,
    );

    final either = await _fxSource.analyzeText(trimmed, redFlags, greenFlags);

    return either.fold(
      (error) => _buildMessage(
        interestProfileId: interestProfileId,
        request: reqModel,
        response: MyAiMsgResponseModel.empty(),
        // Use empty() instead of null
        waveForms: null,
        error: error,
      ),
      (json) => MyAiMsgResponseModel.fromJson(json).fold(
        (error) => _buildMessage(
          interestProfileId: interestProfileId,
          request: reqModel,
          response: MyAiMsgResponseModel.empty(),
          // Use empty() instead of null
          waveForms: null,
          error: error,
        ),
        (respModel) => _buildMessage(
          interestProfileId: interestProfileId,
          request: reqModel,
          response: respModel,
          waveForms: null,
          error: null,
        ),
      ),
    );
  }

  @override
  Future<MyAiMessageRepoModel> analyzeAudio(
    String tempVoicePath,
    String interestProfileId,
  ) async {
    // Step 1: Validate input
    if (tempVoicePath.trim().isEmpty) {
      return _buildMessage(
        interestProfileId: interestProfileId,
        request: MyAiMsgRequestModel(
          text: null,
          voiceUrl: null,
          voicePath: tempVoicePath,
          customRedFlags: [],
          customGreenFlags: [],
        ),
        response: MyAiMsgResponseModel.empty(),
        waveForms: null,
        error: MyError('Temp voice path is required'),
      );
    }

    // Step 2: Check file exists
    final file = File(tempVoicePath);
    if (!await file.exists()) {
      return _buildMessage(
        interestProfileId: interestProfileId,
        request: MyAiMsgRequestModel(
          text: null,
          voiceUrl: null,
          voicePath: tempVoicePath,
          customRedFlags: [],
          customGreenFlags: [],
        ),
        response: MyAiMsgResponseModel.empty(),
        waveForms: null,
        error: MyError('Voice file not found. Please record again.'),
      );
    }

    // Step 3: Read file bytes
    final bytes = await _safeReadBytes(file);
    if (bytes == null) {
      return _buildMessage(
        interestProfileId: interestProfileId,
        request: MyAiMsgRequestModel(
          text: null,
          voiceUrl: null,
          voicePath: tempVoicePath,
          customRedFlags: [],
          customGreenFlags: [],
        ),
        response: MyAiMsgResponseModel.empty(),
        waveForms: null,
        error: MyError('Failed to read audio file'),
      );
    }

    // Step 4: Load user preferences
    final userEither = await sl<MyGetUserUC>()(param: null);
    List<String> redFlags = [];
    List<String> greenFlags = [];

    userEither.fold(
      (err) {
        // User not found or error - continue with empty flags
      },
      (user) {
        redFlags = user.redFlags;
        greenFlags = user.greenFlags;
      },
    );

    // Step 5: Save audio file permanently FIRST (before AI analysis)
    String? savedPath;
    MyError? saveErr;

    final persisted = await _persistVoiceM4a(bytes);
    persisted.fold((e) => saveErr = e, (p) => savedPath = p);

    if (saveErr != null || savedPath == null) {
      return _buildMessage(
        interestProfileId: interestProfileId,
        request: MyAiMsgRequestModel(
          text: null,
          voiceUrl: null,
          voicePath: tempVoicePath,
          customRedFlags: redFlags,
          customGreenFlags: greenFlags,
        ),
        response: MyAiMsgResponseModel.empty(),
        waveForms: null,
        error: MyError('Audio save error: ${saveErr?.message ?? "unknown"}'),
      );
    }

    // Step 6: Extract waveform and analyze audio in parallel
    MyError? respErr, wfErr;
    MyAiMsgResponseModel? respModel;
    List<double>? waveForms;

    // await Future.wait([
    //   _fxSource.analyzeAudio(bytes, redFlags, greenFlags).then((either) {
    //     either.fold((e) => respErr = e, (json) {
    //       final parsed = MyAiMsgResponseModel.fromJson(json);
    //       parsed.fold((e) => respErr = e, (m) => respModel = m);
    //     });
    //   }),
    //   _extractWaveformFromFile(savedPath!).then(
    //     (either) => either.fold((e) => wfErr = e, (wfs) => waveForms = wfs),
    //   ),
    // ]);

    final either = await _fxSource.analyzeAudio(bytes, redFlags, greenFlags);
    either.fold((e) => respErr = e, (json) {
      final parsed = MyAiMsgResponseModel.fromJson(json);
      parsed.fold((e) => respErr = e, (m) => respModel = m);
    });

    // Step 7: Build request model with SAVED path (not temp path)
    final reqModel = MyAiMsgRequestModel(
      text: null,
      voiceUrl: null,
      voicePath: savedPath,
      customRedFlags: redFlags,
      customGreenFlags: greenFlags,
    );

    // Step 8: Determine error and response
    MyError? finalError;
    MyAiMsgResponseModel finalResponse;

    if (respErr != null) {
      finalError = MyError('AI analysis failed: ${respErr!.message}');
      finalResponse = MyAiMsgResponseModel.empty();
    } else {
      finalResponse = respModel ?? MyAiMsgResponseModel.empty();
    }

    // Step 9: Build and return message
    return _buildMessage(
      interestProfileId: interestProfileId,
      request: reqModel,
      response: finalResponse,
      waveForms: waveForms,
      error: finalError,
    );
  }

  // ----------------- Helpers -----------------

  Future<Uint8List?> _safeReadBytes(File f) async {
    try {
      return await f.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  // Future<Either<MyError, List<double>?>> _extractWaveformFromFile(
  //   String path, {
  //   int samples = 50,
  // }) async {
  //   final pc = PlayerController();
  //   try {
  //     await pc.preparePlayer(path: path);
  //     final data = await pc.extractWaveformData(
  //       path: path,
  //       noOfSamples: samples,
  //     );
  //     if (data.isEmpty) return Right(null);
  //     final cleaned = data
  //         .map((v) => (v.isFinite) ? v.toDouble() : 0.0)
  //         .toList();
  //     return Right(cleaned);
  //   } catch (e) {
  //     return Left(MyError('Failed to extract waveform: $e'));
  //   } finally {
  //     pc.dispose();
  //   }
  // }

  Future<Either<MyError, String>> _persistVoiceM4a(Uint8List data) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final voicesDir = Directory('${dir.path}/voices');
      if (!await voicesDir.exists()) {
        await voicesDir.create(recursive: true);
      }
      final fileName = 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      final file = File('${voicesDir.path}/$fileName');
      await file.writeAsBytes(data, flush: true);
      return Right(file.path);
    } catch (e) {
      return Left(MyError('Failed to save audio file: $e'));
    }
  }

  MyAiMessageRepoModel _buildMessage({
    required String interestProfileId,
    required MyAiMsgRequestModel request,
    required MyAiMsgResponseModel
    response, // Never null, use empty() for failures
    required List<double>? waveForms,
    required MyError? error,
  }) {
    return MyAiMessageRepoModel(
      model: MyAiMessageModel(
        userId: 'user-id',
        messageId: Uuid().v4(),
        interestProfileId: interestProfileId,
        request: request,
        response: response,
        waveForms: waveForms,
        lastModifiedAt: DateTime.now(),
        isSynced: false,
        syncError: error?.message,
        status: error != null ? MessageStatus.failed : MessageStatus.sent,
      ),
      error: error,
    );
  }
}
