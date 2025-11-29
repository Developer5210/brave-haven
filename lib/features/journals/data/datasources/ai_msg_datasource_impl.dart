import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import 'ai_msg_datasource.dart';

class ServerErrorMessages {
  // Network errors
  static String noInternet() =>
      'No internet connection. Please check your network and try again.';

  static String connectionTimeout() =>
      'Connection timed out. Please check your internet connection and try again.';

  static String serverUnreachable() =>
      'Cannot reach the server. Please check your internet connection.';

  // Firebase Functions specific errors
  static String functionNotFound() =>
      'Service is currently unavailable. Please try again later or contact support.';

  static String unauthorized() =>
      'Authentication failed. Please log out and log back in.';

  static String permissionDenied() =>
      'You don\'t have permission to perform this action. Please contact support.';

  static String invalidArgument(String? details) =>
      'Invalid request data${details != null ? ": $details" : ""}. Please try again.';

  static String resourceExhausted() =>
      'Service is experiencing high traffic. Please try again in a few moments.';

  static String deadlineExceeded() =>
      'Analysis is taking longer than expected. Our AI models might be warming up. Please try again in a minute.';

  static String alreadyExists() => 'This request has already been processed.';

  static String notFound() =>
      'The requested service is not available. Please update your app.';

  static String aborted() => 'Request was cancelled. Please try again.';

  static String outOfRange() =>
      'Request exceeds allowed limits. Please try with smaller data.';

  static String unimplemented() =>
      'This feature is not yet available. Please update your app.';

  static String internal() =>
      'Server error occurred. Our team has been notified. Please try again later.';

  static String unavailable() =>
      'Service is temporarily unavailable. Please try again in a few moments.';

  static String dataLoss() =>
      'Data corruption detected. Please try again with a new request.';

  static String unauthenticated() =>
      'Your session has expired. Please log in again.';

  // AI Analysis specific errors
  static String aiModelLoading() =>
      'AI models are warming up. This usually takes 30-60 seconds on first use. Please try again.';

  static String audioProcessingFailed() =>
      'Failed to process audio. Please ensure the recording is clear and try again.';

  static String transcriptionFailed() =>
      'Could not transcribe audio. Please speak clearly and try recording again.';

  static String analysisModelTimeout() =>
      'AI analysis timed out. The models may need time to initialize. Please wait a minute and try again.';

  static String textTooShort() =>
      'Text is too short to analyze. Please provide at least a few words.';

  static String textTooLong() =>
      'Text is too long. Please split into smaller messages.';

  static String audioTooShort() =>
      'Audio is too short. Please record for at least 2 seconds.';

  static String audioTooLarge() =>
      'Audio file is too large. Please record shorter messages (max 5 minutes).';

  static String unsupportedFormat() =>
      'Audio format not supported. Please try recording again.';

  // Response parsing errors
  static String emptyResponse() =>
      'Server returned empty response. Please try again.';

  static String invalidResponse() =>
      'Server returned invalid data format. Please try again or contact support.';

  static String missingAnalysisData() =>
      'Analysis data is incomplete. Please try again.';

  // Generic errors
  static String unknownError(String? details) =>
      'An unexpected error occurred${details != null ? ": $details" : ""}. Please try again.';

  static String requestFailed(String operation) =>
      'Failed to $operation. Please check your connection and try again.';
}

class AiMessageFunctionDatasourceImpl implements AiMessageFunctionDatasource {
  final FirebaseFunctions _fx;
  static const _timeout = Duration(seconds: 240);

  AiMessageFunctionDatasourceImpl({FirebaseFunctions? functions})
    : _fx = functions ?? FirebaseFunctions.instanceFor(region: 'us-central1');

  /// Map Firebase Functions error codes to human-readable messages
  MyError _mapFirebaseFunctionsError(FirebaseFunctionsException e) {
    final code = e.code;
    final message = e.message;

    switch (code) {
      case 'not-found':
        return MyError(ServerErrorMessages.functionNotFound());

      case 'permission-denied':
        return MyError(ServerErrorMessages.permissionDenied());

      case 'unauthenticated':
        return MyError(ServerErrorMessages.unauthenticated());

      case 'invalid-argument':
        return MyError(ServerErrorMessages.invalidArgument(message));

      case 'deadline-exceeded':
        // This is likely AI model initialization
        return MyError(ServerErrorMessages.deadlineExceeded());

      case 'resource-exhausted':
        return MyError(ServerErrorMessages.resourceExhausted());

      case 'failed-precondition':
        return MyError(ServerErrorMessages.aiModelLoading());

      case 'aborted':
        return MyError(ServerErrorMessages.aborted());

      case 'out-of-range':
        return MyError(ServerErrorMessages.outOfRange());

      case 'unimplemented':
        return MyError(ServerErrorMessages.unimplemented());

      case 'internal':
        return MyError(ServerErrorMessages.internal());

      case 'unavailable':
        return MyError(ServerErrorMessages.unavailable());

      case 'data-loss':
        return MyError(ServerErrorMessages.dataLoss());

      case 'already-exists':
        return MyError(ServerErrorMessages.alreadyExists());

      case 'cancelled':
        return MyError(ServerErrorMessages.aborted());

      default:
        // Check message for specific AI-related errors
        if (message != null) {
          final msg = message.toLowerCase();

          if (msg.contains('model') &&
              (msg.contains('loading') || msg.contains('initializing'))) {
            return MyError(ServerErrorMessages.aiModelLoading());
          }

          if (msg.contains('timeout') || msg.contains('timed out')) {
            return MyError(ServerErrorMessages.analysisModelTimeout());
          }

          if (msg.contains('transcription') || msg.contains('transcribe')) {
            return MyError(ServerErrorMessages.transcriptionFailed());
          }

          if (msg.contains('audio') && msg.contains('process')) {
            return MyError(ServerErrorMessages.audioProcessingFailed());
          }
        }

        return MyError(ServerErrorMessages.unknownError(message));
    }
  }

  /// Map network/socket errors to human-readable messages
  MyError _mapNetworkError(dynamic error) {
    if (error is SocketException) {
      return MyError(ServerErrorMessages.noInternet());
    }

    if (error is TimeoutException) {
      return MyError(ServerErrorMessages.connectionTimeout());
    }

    if (error is HandshakeException) {
      return MyError(ServerErrorMessages.serverUnreachable());
    }

    final errorString = error.toString().toLowerCase();

    if (errorString.contains('network') || errorString.contains('connection')) {
      return MyError(ServerErrorMessages.noInternet());
    }

    if (errorString.contains('timeout')) {
      return MyError(ServerErrorMessages.connectionTimeout());
    }

    if (errorString.contains('host') || errorString.contains('resolve')) {
      return MyError(ServerErrorMessages.serverUnreachable());
    }

    return MyError(ServerErrorMessages.unknownError(error.toString()));
  }

  Either<MyError, Map<String, dynamic>> _castToMap(dynamic v) {
    if (v == null) {
      return Left(MyError(ServerErrorMessages.emptyResponse()));
    }

    if (v is Map) {
      final out = <String, dynamic>{};
      try {
        v.forEach((k, value) {
          out[(k is String) ? k : k.toString()] = value;
        });
        return Right(out);
      } catch (e) {
        return Left(MyError(ServerErrorMessages.invalidResponse()));
      }
    }

    return Left(MyError(ServerErrorMessages.invalidResponse()));
  }

  /// Validate text input before sending
  Either<MyError, String> _validateText(String text) {
    final t = text.trim();

    if (t.isEmpty) {
      return Left(MyError(ServerErrorMessages.textTooShort()));
    }

    if (t.length < 3) {
      return Left(MyError(ServerErrorMessages.textTooShort()));
    }

    if (t.length > 50000) {
      return Left(MyError(ServerErrorMessages.textTooLong()));
    }

    return Right(t);
  }

  /// Validate audio input before sending
  MyError? _validateAudio(Uint8List bytes) {
    if (bytes.isEmpty) {
      return MyError(ServerErrorMessages.audioTooShort());
    }

    // Minimum audio size check (rough estimate for ~2 seconds of audio)
    if (bytes.length < 10000) {
      return MyError(ServerErrorMessages.audioTooShort());
    }

    // Maximum audio size check (~5 minutes at 64kbps)
    if (bytes.length > 25000000) {
      return MyError(ServerErrorMessages.audioTooLarge());
    }

    return null;
  }

  @override
  Future<Either<MyError, Map<String, dynamic>>> analyzeText(
    String text,
    List<String> customRedFlags,
    List<String> customGreenFlags,
  ) async {
    try {
      // Validate input
      final validationResult = _validateText(text);
      if (validationResult.isLeft()) {
        return validationResult.fold(
          (error) => Left(error),
          (_) => Left(MyError(ServerErrorMessages.textTooShort())),
        );
      }

      final validText = validationResult.getOrElse(() => '');

      final payload = <String, dynamic>{
        'text': validText,
        'custom_red_flags': customRedFlags,
        'custom_green_flags': customGreenFlags,
      };

      final callable = _fx.httpsCallable(
        'analyzetext',
        options: HttpsCallableOptions(timeout: _timeout),
      );

      final r = await callable.call(payload);
      final data = r.data;

      if (data is Map && data.containsKey('result')) {
        return _castToMap(data['result']);
      }

      return _castToMap(data);
    } on FirebaseFunctionsException catch (e) {
      print('🔴 Firebase Functions Error [${e.code}]: ${e.message}');
      return Left(_mapFirebaseFunctionsError(e));
    } on SocketException catch (e) {
      print('🔴 Network Error: $e');
      return Left(MyError(ServerErrorMessages.noInternet()));
    } on TimeoutException catch (e) {
      print('🔴 Timeout Error: $e');
      return Left(MyError(ServerErrorMessages.connectionTimeout()));
    } catch (e) {
      print('🔴 Unexpected Error in analyzeText: $e');
      return Left(_mapNetworkError(e));
    }
  }

  @override
  Future<Either<MyError, Map<String, dynamic>>> analyzeAudio(
    Uint8List bytes,
    List<String> customRedFlags,
    List<String> customGreenFlags,
  ) async {
    try {
      // Validate input
      final validationError = _validateAudio(bytes);
      if (validationError != null) {
        return Left(validationError);
      }

      final fileBase64 = base64Encode(bytes);
      final payload = <String, dynamic>{
        'fileBase64': fileBase64,
        'content_type': 'audio/mp4',
        'original_extension': 'm4a',
        'custom_red_flags': customRedFlags,
        'custom_green_flags': customGreenFlags,
      };

      final callable = _fx.httpsCallable(
        'analyzeaudio',
        options: HttpsCallableOptions(timeout: _timeout),
      );

      final r = await callable.call(payload);
      final data = r.data;

      if (data is Map) {
        if (data.containsKey('result')) {
          final result = data['result'];
          if (result is String) {
            return Right(<String, dynamic>{'text': result});
          }
          if (result is Map) {
            return _castToMap(result);
          }
          return Right(<String, dynamic>{'data': result});
        }
        return _castToMap(data);
      }

      if (data is String) {
        return Right(<String, dynamic>{'text': data});
      }

      return Right(<String, dynamic>{'data': data});
    } on FirebaseFunctionsException catch (e) {
      print('🔴 Firebase Functions Error [${e.code}]: ${e.message}');
      return Left(_mapFirebaseFunctionsError(e));
    } on SocketException catch (e) {
      print('🔴 Network Error: $e');
      return Left(MyError(ServerErrorMessages.noInternet()));
    } on TimeoutException catch (e) {
      print('🔴 Timeout Error: $e');
      return Left(MyError(ServerErrorMessages.analysisModelTimeout()));
    } catch (e) {
      print('🔴 Unexpected Error in analyzeAudio: $e');
      return Left(_mapNetworkError(e));
    }
  }
}
