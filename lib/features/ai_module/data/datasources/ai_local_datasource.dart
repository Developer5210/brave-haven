// lib/features/ai_module/data/datasources/ai_local_datasource.dart

import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/analytics_summary_entity.dart';
import '../models/ai_message_model.dart';
import '../models/analytics_summary_model.dart';
import '../models/evidence_model.dart';
import '../models/sos_model.dart';

abstract class AiLocalDatasource {
  // Messages
  Future<void> saveMessage(AiMessageModel message);

  Future<void> updateMessage(AiMessageModel message);

  Future<void> deleteMessage(String messageId);

  Future<AiMessageModel?> getMessage(String messageId);

  Future<List<AiMessageModel>> getMessagesByProfile(String interestProfileId);

  // NEW: Get last N messages for history
  Future<List<AiMessageModel>> getLastNMessages({
    required String interestProfileId,
    required int limit,
  });

  Future<List<AiMessageModel>> getMessagesForTimeFilter({
    required String interestProfileId,
    required TimeFilter timeFilter,
  });

  // Analytics Summaries
  Future<void> saveAnalyticsSummary(AnalyticsSummaryModel summary);

  Future<AnalyticsSummaryModel?> getAnalyticsSummary({
    required String interestProfileId,
    required TimeFilter timeFilter,
  });

  Future<void> markSummariesAsStale(String interestProfileId);

  Future<void> deleteAnalyticsSummary({
    required String interestProfileId,
    required TimeFilter timeFilter,
  });

  Future<Either<Failure, List<EvidenceModel>>> getAllEvidence();

  Future<Failure?> deleteEvidence(String evidenceId);

  Future<Either<Failure, List<SosModel>>> getAllSos();

  Future<Failure?> deleteSos(String sosId);
}

class AiLocalDatasourceImpl implements AiLocalDatasource {
  final DatabaseHelper dbHelper;

  AiLocalDatasourceImpl({required this.dbHelper});

  // ========================================================================
  // MESSAGES
  // ========================================================================

  @override
  Future<void> saveMessage(AiMessageModel message) async {
    final db = await dbHelper.database;

    final existing = await db.query(
      'ai_messages',
      where: 'message_id = ?',
      whereArgs: [message.messageId],
    );

    if (existing.isNotEmpty) {
      throw Exception('Message with ID ${message.messageId} already exists');
    }

    await db.insert(
      'ai_messages',
      message.toDbRow(),
      conflictAlgorithm: ConflictAlgorithm.fail,
    );
  }

  @override
  Future<void> updateMessage(AiMessageModel message) async {
    final db = await dbHelper.database;

    final count = await db.update(
      'ai_messages',
      message.toDbRow(),
      where: 'message_id = ?',
      whereArgs: [message.messageId],
    );

    if (count == 0) {
      throw Exception('Message not found: ${message.messageId}');
    }
  }

  @override
  Future<void> deleteMessage(String messageId) async {
    final db = await dbHelper.database;

    await db.delete(
      'ai_messages',
      where: 'message_id = ?',
      whereArgs: [messageId],
    );
  }

  @override
  Future<AiMessageModel?> getMessage(String messageId) async {
    final db = await dbHelper.database;

    final results = await db.query(
      'ai_messages',
      where: 'message_id = ?',
      whereArgs: [messageId],
    );

    if (results.isEmpty) return null;

    return AiMessageModel.fromDbRow(results.first);
  }

  @override
  Future<List<AiMessageModel>> getMessagesByProfile(
    String interestProfileId,
  ) async {
    final db = await dbHelper.database;

    final results = await db.query(
      'ai_messages',
      where: 'interest_profile_id = ?',
      whereArgs: [interestProfileId],
      orderBy: 'timestamp DESC',
    );

    return results.map((row) => AiMessageModel.fromDbRow(row)).toList();
  }

  // NEW: Get last N messages for conversation history
  @override
  Future<List<AiMessageModel>> getLastNMessages({
    required String interestProfileId,
    required int limit,
  }) async {
    final db = await dbHelper.database;

    final results = await db.query(
      'ai_messages',
      where: 'interest_profile_id = ?',
      whereArgs: [interestProfileId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );

    // Reverse to chronological order (oldest first)
    final messages = results
        .map((row) => AiMessageModel.fromDbRow(row))
        .toList();
    return messages.reversed.toList();
  }

  @override
  Future<List<AiMessageModel>> getMessagesForTimeFilter({
    required String interestProfileId,
    required TimeFilter timeFilter,
  }) async {
    final db = await dbHelper.database;
    final now = DateTime.now().toUtc();

    // Calculate cutoff date
    DateTime? cutoffDate;
    if (timeFilter == TimeFilter.week) {
      cutoffDate = now.subtract(const Duration(days: 7));
    } else if (timeFilter == TimeFilter.month) {
      cutoffDate = now.subtract(const Duration(days: 30));
    }

    // Build query
    String whereClause = 'interest_profile_id = ?';
    List<dynamic> whereArgs = [interestProfileId];

    if (cutoffDate != null) {
      whereClause += ' AND timestamp >= ?';
      whereArgs.add(cutoffDate.toIso8601String());
    }

    final results = await db.query(
      'ai_messages',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'timestamp ASC', // Chronological for analytics
    );

    return results.map((row) => AiMessageModel.fromDbRow(row)).toList();
  }

  // ========================================================================
  // ANALYTICS SUMMARIES
  // ========================================================================

  @override
  Future<void> saveAnalyticsSummary(AnalyticsSummaryModel summary) async {
    final db = await dbHelper.database;

    await db.insert(
      'analytics_summaries',
      summary.toDbRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<AnalyticsSummaryModel?> getAnalyticsSummary({
    required String interestProfileId,
    required TimeFilter timeFilter,
  }) async {
    final db = await dbHelper.database;

    final results = await db.query(
      'analytics_summaries',
      where: 'interest_profile_id = ? AND time_filter = ?',
      whereArgs: [interestProfileId, timeFilter.name],
    );

    if (results.isEmpty) return null;

    return AnalyticsSummaryModel.fromDbRow(results.first);
  }

  @override
  Future<void> markSummariesAsStale(String interestProfileId) async {
    final db = await dbHelper.database;

    await db.update(
      'analytics_summaries',
      {'is_stale': 'true'},
      where: 'interest_profile_id = ?',
      whereArgs: [interestProfileId],
    );
  }

  @override
  Future<void> deleteAnalyticsSummary({
    required String interestProfileId,
    required TimeFilter timeFilter,
  }) async {
    final db = await dbHelper.database;

    await db.delete(
      'analytics_summaries',
      where: 'interest_profile_id = ? AND time_filter = ?',
      whereArgs: [interestProfileId, timeFilter.name],
    );
  }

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
}
