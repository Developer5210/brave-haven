//

import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/failures.dart';
import '../models/recording_result_model.dart';
import '../models/recording_status_model.dart';
import '../models/safety_word_model.dart';
import '../models/service_config_model.dart';
import '../models/service_status_model.dart';
import 'safety_datasource.dart';

class SafetyWordsDatasourceImpl implements SafetyWordsDatasource {
  static const _channel = MethodChannel('com.wakeword.detector/audio');
  static const _table = 'wake_words';
  final DatabaseHelper _dbh;

  SafetyWordsDatasourceImpl(this._dbh);

  @override
  Future<bool> isModelReady() async {
    try {
      final res = await _channel.invokeMethod('isModelReady');
      return (res as bool?) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Safe Words

  @override
  Future<Either<Failure, SafeWordRecordingResultModel>>
  recordAndRecognize() async {
    try {
      final res = await _channel.invokeMethod('recordAndRecognize');
      if (res is Map) {
        final model = SafeWordRecordingResultModel(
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
  Future<Failure?> saveSafetyWord(SafetyWordModel model) async {
    try {
      final err = model.validate();
      if (err != null) return err;

      final db = await _dbh.database;
      await db.insert(
        _table,
        model.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return null;
    } catch (e) {
      return CacheFailure('Safety word save failed: $e');
    }
  }

  @override
  Future<Failure?> deleteSafetyWord(String safetyWordId) async {
    try {
      final db = await _dbh.database;
      final count = await db.delete(
        _table,
        where: 'wake_word_id = ?',
        whereArgs: [safetyWordId],
      );
      if (count == 0) return NotFoundFailure('Safety word not found');
      return null;
    } catch (e) {
      return CacheFailure('Safety word delete failed: $e');
    }
  }

  @override
  Future<Either<Failure, List<SafetyWordModel>>> getAllSafetyWords() async {
    try {
      final db = await _dbh.database;
      final rows = await db.query(_table, orderBy: 'last_modified_at DESC');
      return Right(rows.map(SafetyWordModel.fromJson).toList());
    } catch (e) {
      return Left(CacheFailure('Safety words getAll failed: $e'));
    }
  }

  @override
  Future<Failure?> updateEvidenceWithLocalPath(
    String evidenceId,
    String localPath,
  ) async {
    try {
      final db = await _dbh.database;

      // First, check if the evidence exists
      final existingRows = await db.query(
        'evidence',
        where: 'evidence_id = ?',
        whereArgs: [evidenceId],
        limit: 1,
      );

      if (existingRows.isEmpty) {
        return NotFoundFailure('Evidence not found in DB: $evidenceId');
      }

      // Update directly without fetching all evidence
      final now = DateTime.now().toIso8601String();

      final updateCount = await db.update(
        'evidence',
        {'recording_path': localPath, 'last_modified_at': now},
        where: 'evidence_id = ?',
        whereArgs: [evidenceId],
      );

      if (updateCount > 0) {
        print('Successfully updated evidence with local path: $evidenceId');
        return null;
      } else {
        return CacheFailure('Failed to update evidence: $evidenceId');
      }
    } catch (e) {
      return CacheFailure('Failed to update database: $e');
    }
  }

  ///Background Service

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
