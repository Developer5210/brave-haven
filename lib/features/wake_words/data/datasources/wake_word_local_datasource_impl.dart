// lib/features/wake_words/data/datasources/wake_word_local_datasource_impl.dart

import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/failures.dart';
import '../models/evidence_model.dart';
import '../models/sos_model.dart';
import '../models/wake_word_model.dart';
import 'wake_word_local_datasource.dart';

class WakeWordLocalDatasourceImpl implements WakeWordLocalDatasource {
  static const _table = 'wake_words';
  final DatabaseHelper _dbh;

  WakeWordLocalDatasourceImpl(this._dbh);

  @override
  Future<Failure?> save(WakeWordModel model) async {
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
      return CacheFailure('Wake word save failed: $e');
    }
  }

  @override
  Future<Failure?> delete(String wakeWordId) async {
    try {
      final db = await _dbh.database;
      final count = await db.delete(
        _table,
        where: 'wake_word_id = ?',
        whereArgs: [wakeWordId],
      );
      if (count == 0) return NotFoundFailure('Wake word not found');
      return null;
    } catch (e) {
      return CacheFailure('Wake word delete failed: $e');
    }
  }

  @override
  Future<Either<Failure, List<WakeWordModel>>> getAll() async {
    try {
      final db = await _dbh.database;
      final rows = await db.query(_table, orderBy: 'last_modified_at DESC');
      return Right(rows.map(WakeWordModel.fromJson).toList());
    } catch (e) {
      return Left(CacheFailure('Wake words getAll failed: $e'));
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

  @override
  Future<Either<Failure, List<EvidenceModel>>> getAllEvidence() async {
    try {
      final db = await _dbh.database;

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
      final db = await _dbh.database;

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
      final db = await _dbh.database;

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

      print('✅ Loaded ${rows.length} SOS records from database');

      final models = rows.map((row) {
        print('📋 Processing SOS: ${row['sos_id']}');
        print('   sent_to length: ${(row['sent_to'] as String?)?.length ?? 0}');

        return SosModel.fromJson(row);
      }).toList();

      print('✅ Parsed ${models.length} SOS models');

      return Right(models);
    } catch (e, stackTrace) {
      print('❌ Error loading SOS: $e');
      print('Stack trace: $stackTrace');
      return Left(CacheFailure('Failed to load SOS: $e'));
    }
  }

  @override
  Future<Failure?> deleteSos(String sosId) async {
    try {
      final db = await _dbh.database;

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
}
