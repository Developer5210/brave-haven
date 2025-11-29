// lib/features/wake_words/data/datasources/wake_word_local_datasource_impl.dart

import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/failures.dart';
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
  Future<Either<Failure, List<WakeWordModel>>> getUnsynced() async {
    try {
      final db = await _dbh.database;
      final rows = await db.query(
        _table,
        where: "is_synced = 'false'",
        orderBy: 'last_modified_at DESC',
      );
      return Right(rows.map(WakeWordModel.fromJson).toList());
    } catch (e) {
      return Left(CacheFailure('Wake words getUnsynced failed: $e'));
    }
  }

  @override
  Future<Failure?> markAllSynced() async {
    try {
      final db = await _dbh.database;
      await db.update(_table, {
        'is_synced': 'true',
        'sync_error': null,
        'last_modified_at': DateTime.now().toIso8601String(),
      });
      return null;
    } catch (e) {
      return CacheFailure('Wake words markAllSynced failed: $e');
    }
  }

  @override
  Future<Failure?> markAsFailed(String wakeWordId, String error) async {
    try {
      final db = await _dbh.database;
      await db.update(
        _table,
        {
          'is_synced': 'false',
          'sync_error': error,
          'last_modified_at': DateTime.now().toIso8601String(),
        },
        where: 'wake_word_id = ?',
        whereArgs: [wakeWordId],
      );
      return null;
    } catch (e) {
      return CacheFailure('Wake word markAsFailed failed: $e');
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
}
