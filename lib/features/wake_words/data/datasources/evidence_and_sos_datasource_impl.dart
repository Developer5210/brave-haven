// lib/features/wake_words/data/datasources/evidence_and_sos_datasource_impl.dart

import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/failures.dart';
import '../models/evidence_model.dart';
import '../models/recording_status_model.dart';
import '../models/sos_model.dart';
import 'evidence_and_sos_datasource.dart';

class EvidenceAndSosDatasourceImpl implements EvidenceAndSosDatasource {
  final DatabaseHelper dbHelper;
  static const _channel = MethodChannel('com.wakeword.detector/audio');

  EvidenceAndSosDatasourceImpl(this.dbHelper);

  @override
  Future<Either<Failure, List<EvidenceModel>>> getAllEvidence() async {
    try {
      final db = await dbHelper.database;

      final rows = await db.rawQuery('''
        SELECT e.*,
               p.name AS profile_name,
               p.email AS profile_email,
               p.phone AS profile_phone,
               p.gender AS profile_gender,
               p.image_url AS profile_image_url,
               p.image_local_path AS profile_image_local_path,
               p.address AS profile_address,
               p.social_links AS profile_social_links
        FROM evidence e
        LEFT JOIN interest_profiles p ON p.profile_id = e.profile_id
        ORDER BY e.last_modified_at DESC
      ''');

      final models = rows.map((row) => EvidenceModel.fromJson(row)).toList();
      return Right(models);
    } catch (e) {
      return Left(CacheFailure('Failed to load evidence: $e'));
    }
  }

  @override
  Future<Failure?> deleteEvidence(String evidenceId) async {
    try {
      final db = await dbHelper.database;

      final count = await db.delete(
        'evidence',
        where: 'evidence_id = ?',
        whereArgs: [evidenceId],
      );

      if (count == 0) {
        return NotFoundFailure('Evidence not found');
      }

      return null;
    } catch (e) {
      return CacheFailure('Failed to delete evidence: $e');
    }
  }

  @override
  Future<Either<Failure, List<SosModel>>> getAllSos() async {
    try {
      final db = await dbHelper.database;

      final rows = await db.rawQuery('''
        SELECT s.*,
               p.name AS profile_name,
               p.email AS profile_email,
               p.phone AS profile_phone,
               p.gender AS profile_gender,
               p.image_url AS profile_image_url,
               p.image_local_path AS profile_image_local_path,
               p.address AS profile_address,
               p.social_links AS profile_social_links
        FROM sos_history s
        LEFT JOIN interest_profiles p ON p.profile_id = s.profile_id
        ORDER BY s.last_modified_at DESC
      ''');

      final models = rows.map((row) {
        // Parse sent_to recipients
        final sentToRaw = row['sent_to'] as String?;
        List<String> sentToList = [];

        if (sentToRaw != null && sentToRaw.isNotEmpty) {
          try {
            final decoded = jsonDecode(sentToRaw);
            if (decoded is List) {
              sentToList = decoded.map((e) => e.toString()).toList();
            } else if (decoded is String) {
              // Handle CSV format
              sentToList = decoded.split(',').map((e) => e.trim()).toList();
            }
          } catch (_) {
            // Fallback: treat as CSV
            sentToList = sentToRaw.split(',').map((e) => e.trim()).toList();
          }
        }

        return SosModel.fromJson({
          ...row,
          'sent_to': sentToList, // Pass as list
        });
      }).toList();

      return Right(models);
    } catch (e) {
      print('❌ Error loading SOS: $e');
      return Left(CacheFailure('Failed to load SOS: $e'));
    }
  }

  @override
  Future<Failure?> deleteSos(String sosId) async {
    try {
      final db = await dbHelper.database;

      final count = await db.delete(
        'sos_history',
        where: 'sos_id = ?',
        whereArgs: [sosId],
      );

      if (count == 0) {
        return NotFoundFailure('SOS not found');
      }

      return null;
    } catch (e) {
      return CacheFailure('Failed to delete SOS: $e');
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
