import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/error.dart';
import '../models/jnl_model.dart';
import 'jnl_local_datasource.dart';

class AiMessageLocalDatasourceImpl extends AiMessageLocalDatasource {
  final DatabaseHelper _dbHelper;
  static const String _tableName = 'ai_messages';

  AiMessageLocalDatasourceImpl(this._dbHelper);

  // ---- helpers --------------------------------------------------------------

  String _nowIso() => DateTime.now().toIso8601String();

  MyError _mapDbError(DatabaseException e, {String where = ''}) {
    final ctx = where.isEmpty ? '' : ' ($where)';
    if (e.isOpenFailedError()) return MyError('DB open failed$ctx.');
    if (e.isDatabaseClosedError()) return MyError('DB is closed$ctx.');
    if (e.isNoSuchTableError(_tableName)) {
      return MyError('Missing table "$_tableName"$ctx. Did you run onCreate?');
    }
    if (e.isUniqueConstraintError()) return MyError('Unique constraint$ctx.');
    if (e.isSyntaxError()) return MyError('SQL syntax error$ctx.');
    return MyError('DB error$ctx: ${e.toString()}');
  }

  /// Normalize a row headed to SQLite to match your schema:
  /// - `is_synced` → 'true'/'false'
  /// - `last_modified_at` → UTC ISO-8601
  /// - Leaves request/response/wave_forms JSON columns as provided by `toDbRow()`
  Map<String, Object?> _normalizeForDb(
    Map<String, Object?> row, {
    bool forceUnsynced = false,
  }) {
    final data = Map<String, Object?>.from(row);

    // Ensure PK & required fields presence (defensive)
    if (data['message_id'] == null || (data['message_id'] as String).isEmpty) {
      throw ArgumentError('message_id is required');
    }
    if (data['interest_profile_id'] == null ||
        (data['interest_profile_id'] as String).isEmpty) {
      throw ArgumentError('interest_profile_id is required');
    }

    // Normalize is_synced → TEXT
    final isSyncedRaw = forceUnsynced ? 'false' : data['is_synced'];
    data['is_synced'] = _asBoolString(isSyncedRaw);

    // Normalize last_modified_at → ISO-8601 UTC
    data['last_modified_at'] =
        _coerceIso(data['last_modified_at']) ?? _nowIso();

    return data;
  }

  String _asBoolString(Object? v) {
    if (v is bool) return v ? 'true' : 'false';
    if (v is num) return v != 0 ? 'true' : 'false';
    if (v is String) {
      final s = v.trim().toLowerCase();
      return (s == 'true' || s == '1' || s == 'yes') ? 'true' : 'false';
    }
    return 'false';
  }

  String? _coerceIso(Object? v) {
    if (v == null) return null;
    if (v is String) {
      // Assume already ISO if parsable
      final dt = DateTime.tryParse(v);
      return dt?.toIso8601String();
    }
    if (v is int) {
      return DateTime.fromMillisecondsSinceEpoch(
        v,
        isUtc: true,
      ).toIso8601String();
    }
    if (v is DateTime) return v.toIso8601String();
    return null;
  }

  // ---- CRUD -----------------------------------------------------------------

  @override
  Future<MyError?> save(MyAiMessageModel message) async {
    try {
      final db = await _dbHelper.database;

      // Build/normalize row; mark new local writes as unsynced
      final row = _normalizeForDb(message.toDbRow(), forceUnsynced: true);

      // Prevent silent overwrite; check existence first
      final existing = await db.query(
        _tableName,
        where: 'message_id = ?',
        whereArgs: [row['message_id']],
        limit: 1,
      );
      if (existing.isNotEmpty) {
        return MyError('Message already exists');
      }

      await db.insert(
        _tableName,
        row,
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      return null;
    } on DatabaseException catch (e) {
      return _mapDbError(e, where: 'save');
    } on ArgumentError catch (e) {
      return MyError('Validation failed: ${e.message}');
    } catch (e) {
      return MyError('Save failed: $e');
    }
  }

  @override
  Future<Either<MyError, MyAiMessageModel>> get(String messageId) async {
    try {
      final db = await _dbHelper.database;

      final results = await db.query(
        _tableName,
        where: 'message_id = ?',
        whereArgs: [messageId],
        limit: 1,
      );
      if (results.isEmpty) {
        return Left(MyError('Message not found'));
      }

      return Right(MyAiMessageModel.fromDbRow(results.first));
    } on DatabaseException catch (e) {
      return Left(_mapDbError(e, where: 'get'));
    } catch (e) {
      return Left(MyError('Get failed: $e'));
    }
  }

  @override
  Future<Either<MyError, List<MyAiMessageModel>>> getByProfile(
    String profileId,
  ) async {
    try {
      final db = await _dbHelper.database;

      final results = await db.query(
        _tableName,
        where: 'interest_profile_id = ?',
        whereArgs: [profileId],
        orderBy: 'last_modified_at DESC',
      );

      final messages = results
          .map((m) => MyAiMessageModel.fromDbRow(m))
          .toList();
      return Right(messages);
    } on DatabaseException catch (e) {
      return Left(_mapDbError(e, where: 'getByProfile'));
    } catch (e) {
      return Left(MyError('List by profile failed: $e'));
    }
  }

  @override
  Future<MyError?> update(MyAiMessageModel message) async {
    try {
      final db = await _dbHelper.database;
      final row = _normalizeForDb(message.toDbRow(), forceUnsynced: true);

      // Ensure the row exists
      final existing = await db.query(
        _tableName,
        where: 'message_id = ?',
        whereArgs: [row['message_id']],
        limit: 1,
      );
      if (existing.isEmpty) return MyError('Message not found');

      final count = await db.update(
        _tableName,
        row,
        where: 'message_id = ?',
        whereArgs: [row['message_id']],
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      return count > 0 ? null : MyError('Update affected 0 rows');
    } on DatabaseException catch (e) {
      return _mapDbError(e, where: 'update');
    } on ArgumentError catch (e) {
      return MyError('Validation failed: ${e.message}');
    } catch (e) {
      return MyError('Update failed: $e');
    }
  }

  @override
  Future<MyError?> delete(String messageId) async {
    try {
      final db = await _dbHelper.database;
      final count = await db.delete(
        _tableName,
        where: 'message_id = ?',
        whereArgs: [messageId],
      );
      return count > 0 ? null : MyError('Message not found');
    } on DatabaseException catch (e) {
      return _mapDbError(e, where: 'delete');
    } catch (e) {
      return MyError('Delete failed: $e');
    }
  }
}
