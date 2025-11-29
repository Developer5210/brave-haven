import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/error.dart';

abstract class SyncLocalDatasource {
  Future<MyError?> replaceUserIdPlaceholders(String actualUserId);

  Future<Either<MyError, List<Map<String, dynamic>>>> getUnsyncedRecords(
    String tableName,
  );

  Future<MyError?> markAsSynced({
    required String tableName,
    required String idColumn,
    required String recordId,
  });

  Future<MyError?> updateSyncError({
    required String tableName,
    required String idColumn,
    required String recordId,
    required String error,
  });

  Future<MyError?> forceDeleteRecord({
    required String tableName,
    required String idColumn,
    required String recordId,
  });

  Future<Either<MyError, int>> getUnsyncedCount(String tableName);

  // NEW: Clear all local data
  Future<MyError?> clearAllLocalData();

  // NEW: Get detailed unsynced records for logout warning
  Future<Either<MyError, Map<String, List<String>>>> getUnsyncedRecordDetails();
}

class SyncLocalDatasourceImpl implements SyncLocalDatasource {
  Database? _db;

  Future<Database> _dbOrOpen() async =>
      _db ??= await DatabaseHelper.instance.database;

  @override
  Future<MyError?> replaceUserIdPlaceholders(String actualUserId) async {
    try {
      final db = await _dbOrOpen();

      await db.transaction((txn) async {
        await txn.update(
          'interest_profiles',
          {'user_id': actualUserId},
          where: 'user_id = ?',
          whereArgs: ['user-id'],
        );

        await txn.update(
          'ai_messages',
          {'user_id': actualUserId},
          where: 'user_id = ?',
          whereArgs: ['user-id'],
        );

        await txn.update(
          'notes',
          {'user_id': actualUserId},
          where: 'user_id = ?',
          whereArgs: ['user-id'],
        );

        await txn.update(
          'trusted_contacts',
          {'user_id': actualUserId},
          where: 'user_id = ?',
          whereArgs: ['user-id'],
        );

        await txn.update(
          'wake_words',
          {'user_id': actualUserId},
          where: 'user_id = ?',
          whereArgs: ['user-id'],
        );

        await txn.update(
          'evidence',
          {'user_id': actualUserId},
          where: 'user_id = ?',
          whereArgs: ['user-id'],
        );

        await txn.update(
          'sos_history',
          {'user_id': actualUserId},
          where: 'user_id = ?',
          whereArgs: ['user-id'],
        );
      });

      return null;
    } on DatabaseException catch (e) {
      return MyError('Failed to replace user IDs: ${e.toString()}');
    } catch (e) {
      return MyError('Failed to replace user IDs: $e');
    }
  }

  @override
  Future<Either<MyError, List<Map<String, dynamic>>>> getUnsyncedRecords(
    String tableName,
  ) async {
    try {
      final db = await _dbOrOpen();

      final records = await db.query(
        tableName,
        where: 'is_synced = ?',
        whereArgs: ['false'],
        orderBy: 'last_modified_at DESC',
      );

      return Right(records);
    } on DatabaseException catch (e) {
      return Left(MyError('Failed to get unsynced records: ${e.toString()}'));
    } catch (e) {
      return Left(MyError('Failed to get unsynced records: $e'));
    }
  }

  @override
  Future<MyError?> markAsSynced({
    required String tableName,
    required String idColumn,
    required String recordId,
  }) async {
    try {
      final db = await _dbOrOpen();

      await db.update(
        tableName,
        {'is_synced': 'true', 'sync_error': null},
        where: '$idColumn = ?',
        whereArgs: [recordId],
      );

      return null;
    } on DatabaseException catch (e) {
      return MyError('Failed to mark as synced: ${e.toString()}');
    } catch (e) {
      return MyError('Failed to mark as synced: $e');
    }
  }

  @override
  Future<MyError?> updateSyncError({
    required String tableName,
    required String idColumn,
    required String recordId,
    required String error,
  }) async {
    try {
      final db = await _dbOrOpen();

      await db.update(
        tableName,
        {'sync_error': error},
        where: '$idColumn = ?',
        whereArgs: [recordId],
      );

      return null;
    } on DatabaseException catch (e) {
      return MyError('Failed to update sync error: ${e.toString()}');
    } catch (e) {
      return MyError('Failed to update sync error: $e');
    }
  }

  @override
  Future<MyError?> forceDeleteRecord({
    required String tableName,
    required String idColumn,
    required String recordId,
  }) async {
    try {
      final db = await _dbOrOpen();

      await db.delete(tableName, where: '$idColumn = ?', whereArgs: [recordId]);

      return null;
    } on DatabaseException catch (e) {
      return MyError('Failed to delete record: ${e.toString()}');
    } catch (e) {
      return MyError('Failed to delete record: $e');
    }
  }

  @override
  Future<Either<MyError, int>> getUnsyncedCount(String tableName) async {
    try {
      final db = await _dbOrOpen();

      final result = await db.query(
        tableName,
        columns: ['COUNT(*) as count'],
        where: 'is_synced = ?',
        whereArgs: ['false'],
      );

      final count = result.isNotEmpty
          ? (result.first['count'] as int?) ?? 0
          : 0;
      return Right(count);
    } on DatabaseException catch (e) {
      return Left(MyError('Failed to get unsynced count: ${e.toString()}'));
    } catch (e) {
      return Left(MyError('Failed to get unsynced count: $e'));
    }
  }

  // NEW: Clear all local data on logout
  @override
  Future<MyError?> clearAllLocalData() async {
    try {
      final db = await _dbOrOpen();

      await db.transaction((txn) async {
        // Delete all records from all tables
        await txn.delete('interest_profiles');
        await txn.delete('ai_messages');
        await txn.delete('notes');
        await txn.delete('trusted_contacts');
        await txn.delete('wake_words');
        await txn.delete('evidence');
        await txn.delete('sos_history');
        await txn.delete('users');
      });

      return null;
    } on DatabaseException catch (e) {
      return MyError('Failed to clear local data: ${e.toString()}');
    } catch (e) {
      return MyError('Failed to clear local data: $e');
    }
  }

  // NEW: Get detailed unsynced records for logout warning
  @override
  Future<Either<MyError, Map<String, List<String>>>>
  getUnsyncedRecordDetails() async {
    try {
      final db = await _dbOrOpen();
      final details = <String, List<String>>{};

      // Interest Profiles
      final profiles = await db.query(
        'interest_profiles',
        columns: ['name'],
        where: 'is_synced = ?',
        whereArgs: ['false'],
      );
      if (profiles.isNotEmpty) {
        details['Interest Profiles'] = profiles
            .map((p) => p['name'] as String? ?? 'Unnamed')
            .toList();
      }

      // Notes
      final notes = await db.query(
        'notes',
        columns: ['title'],
        where: 'is_synced = ?',
        whereArgs: ['false'],
      );
      if (notes.isNotEmpty) {
        details['Notes'] = notes
            .map((n) => n['title'] as String? ?? 'Untitled')
            .toList();
      }

      // Trusted Contacts
      final contacts = await db.query(
        'trusted_contacts',
        columns: ['name'],
        where: 'is_synced = ?',
        whereArgs: ['false'],
      );
      if (contacts.isNotEmpty) {
        details['Trusted Contacts'] = contacts
            .map((c) => c['name'] as String? ?? 'Unnamed')
            .toList();
      }

      // AI Messages
      final messages = await db.query(
        'ai_messages',
        columns: ['message_id'],
        where: 'is_synced = ?',
        whereArgs: ['false'],
      );
      if (messages.isNotEmpty) {
        details['AI Messages'] = ['${messages.length} conversations'];
      }

      // Wake Words
      final wakeWords = await db.query(
        'wake_words',
        columns: ['text'],
        where: 'is_synced = ?',
        whereArgs: ['false'],
      );
      if (wakeWords.isNotEmpty) {
        details['Wake Words'] = wakeWords
            .map((w) => w['text'] as String? ?? 'Unnamed')
            .toList();
      }

      // Evidence
      final evidence = await db.query(
        'evidence',
        columns: ['evidence_id'],
        where: 'is_synced = ?',
        whereArgs: ['false'],
      );
      if (evidence.isNotEmpty) {
        details['Evidence'] = ['${evidence.length} recordings'];
      }

      // SOS History
      final sosHistory = await db.query(
        'sos_history',
        columns: ['sos_id'],
        where: 'is_synced = ?',
        whereArgs: ['false'],
      );
      if (sosHistory.isNotEmpty) {
        details['SOS History'] = ['${sosHistory.length} emergency events'];
      }

      return Right(details);
    } on DatabaseException catch (e) {
      return Left(MyError('Failed to get unsynced details: ${e.toString()}'));
    } catch (e) {
      return Left(MyError('Failed to get unsynced details: $e'));
    }
  }
}
