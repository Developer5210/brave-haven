import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';

import '../../../../core/errors/failures.dart';
import '../models/recording_result_model.dart';
import '../models/recording_status_model.dart';
import '../models/service_config_model.dart';
import '../models/service_status_model.dart';
import 'wake_word_native_datasource.dart';

class WakeWordNativeDatasourceImpl implements WakeWordNativeDatasource {
  static const _channel = MethodChannel('com.wakeword.detector/audio');

  @override
  Future<bool> isModelReady() async {
    try {
      final res = await _channel.invokeMethod('isModelReady');
      return (res as bool?) ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Either<Failure, RecordingResultModel>> recordAndRecognize() async {
    try {
      final res = await _channel.invokeMethod('recordAndRecognize');
      if (res is Map) {
        final model = RecordingResultModel(
          text: res['text'],
          audioPath: res['audioPath'],
        );

        final validate = model.validate();
        if (validate != null) {
          return Left(validate);
        }
        return Right(model);
      }
      return Left(ServerFailure('Unexpected native response'));
    } on PlatformException catch (e) {
      return Left(ServerFailure('Native error [${e.code}]: ${e.message}'));
    } catch (e) {
      return Left(ServerFailure('recordAndRecognize failed: $e'));
    }
  }

  @override
  Future<Failure?> startListeningService(ServiceConfigModel service) async {
    try {
      final validate = service.validate();
      if (validate != null) {
        return validate;
      }
      await _channel.invokeMethod('startListeningService', service.toJson());
      return null;
    } on PlatformException catch (e) {
      return ServerFailure('Native error [${e.code}]: ${e.message}');
    } catch (e) {
      return ServerFailure('startListeningService failed: $e');
    }
  }

  @override
  Future<Failure?> stopListeningService() async {
    try {
      await _channel.invokeMethod('stopListeningService');
      return null;
    } on PlatformException catch (e) {
      return ServerFailure('Native error [${e.code}]: ${e.message}');
    } catch (e) {
      return ServerFailure('stopListeningService failed: $e');
    }
  }

  @override
  Future<Either<Failure, ServiceStatusModel>> getServiceStatus() async {
    try {
      final res = await _channel.invokeMethod('getServiceStatus');
      if (res is Map) {
        return Right(
          ServiceStatusModel.fromDbRow(Map<String, dynamic>.from(res)),
        );
      }
      return Left(ServerFailure('Unexpected native response'));
    } on PlatformException catch (e) {
      return Left(ServerFailure('Native error [${e.code}]: ${e.message}'));
    } catch (e) {
      return Left(ServerFailure('getServiceStatus failed: $e'));
    }
  }

  @override
  Future<Either<Failure, RecordingStatusModel>> getRecordingStatus() async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'getRecordingStatus',
      );

      if (result == null) {
        return Left(ServerFailure('No recording status available'));
      }

      final model = RecordingStatusModel.fromNative(
        Map<String, dynamic>.from(result),
      );

      return Right(model);
    } on PlatformException catch (e) {
      return Left(ServerFailure('Native error: ${e.message}'));
    } catch (e) {
      return Left(ServerFailure('Failed to get recording status: $e'));
    }
  }

  @override
  Future<Failure?> stopAndSaveRecording() async {
    try {
      await _channel.invokeMethod('stopAndSaveRecording');
      return null;
    } on PlatformException catch (e) {
      return ServerFailure('Failed to save recording: ${e.message}');
    } catch (e) {
      return ServerFailure('Failed to save recording: $e');
    }
  }
}
