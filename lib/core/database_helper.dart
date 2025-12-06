import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'brave_haven.db';
  static const _dbVersion = 1; // Fresh start - version 1

  // ⭐ NEW: Schema signature to detect changes
  // Change this string whenever you modify the schema to force recreation
  static const _schemaSignature =
      'v1_2024_12_06_sos_individualized'; // Update this on schema changes

  Database? _db;
  Future<Database>? _opening;
  final Completer<void> _ready = Completer<void>();

  Future<Database> get database async {
    if (_db != null) return _db!;

    _opening ??= _open();
    try {
      _db = await _opening!;
      if (!_ready.isCompleted) _ready.complete();
      return _db!;
    } catch (e) {
      if (!_ready.isCompleted) _ready.completeError(e);
      rethrow;
    } finally {
      if (_db == null) _opening = null;
    }
  }

  Future<Database> _open() async {
    final dbDir = await getDatabasesPath();
    final path = p.join(dbDir, _dbName);

    // ⭐ NEW: Check if we need to force recreation
    final needsRecreation = await _needsSchemaRecreation(path);

    if (needsRecreation) {
      print('🔄 DatabaseHelper: Schema mismatch detected - forcing recreation');
      await _forceRecreateDatabase(path);
    }

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  // ⭐ NEW: Check if schema needs recreation
  Future<bool> _needsSchemaRecreation(String dbPath) async {
    try {
      // Check if database exists
      final exists = await databaseFactory.databaseExists(dbPath);
      if (!exists) {
        print('📦 DatabaseHelper: Database does not exist - will create fresh');
        return false; // Will be created by onCreate
      }

      // Open existing database to check schema signature
      final db = await openDatabase(dbPath, readOnly: true);

      try {
        // Try to read our schema signature from a metadata table
        final result = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='_schema_metadata'",
        );

        if (result.isEmpty) {
          print(
            '⚠️ DatabaseHelper: No schema metadata found - forcing recreation',
          );
          await db.close();
          return true;
        }

        // Check stored signature
        final sigResult = await db.rawQuery(
          'SELECT signature FROM _schema_metadata LIMIT 1',
        );

        if (sigResult.isEmpty) {
          print(
            '⚠️ DatabaseHelper: Empty schema signature - forcing recreation',
          );
          await db.close();
          return true;
        }

        final storedSignature = sigResult.first['signature'] as String;

        if (storedSignature != _schemaSignature) {
          print('⚠️ DatabaseHelper: Schema signature mismatch');
          print('   Expected: $_schemaSignature');
          print('   Found: $storedSignature');
          print('   🔄 Forcing recreation...');
          await db.close();
          return true;
        }

        print(
          '✅ DatabaseHelper: Schema signature matches - no recreation needed',
        );
        await db.close();
        return false;
      } catch (e) {
        print('⚠️ DatabaseHelper: Error checking schema - forcing recreation');
        print('   Error: $e');
        await db.close();
        return true;
      }
    } catch (e) {
      print(
        '⚠️ DatabaseHelper: Error during schema check - will attempt recreation',
      );
      print('   Error: $e');
      return true;
    }
  }

  // ⭐ NEW: Force database recreation
  Future<void> _forceRecreateDatabase(String dbPath) async {
    try {
      print('🗑️ DatabaseHelper: Deleting old database...');

      // Close any open connection
      if (_db != null) {
        await _db!.close();
        _db = null;
      }

      // Delete the database file
      await databaseFactory.deleteDatabase(dbPath);

      print('✅ DatabaseHelper: Old database deleted successfully');
    } catch (e) {
      print('❌ DatabaseHelper: Error deleting database: $e');
      rethrow;
    }
  }

  Future<void> _createDB(Database db, int version) async {
    print('🏗️ DatabaseHelper: Creating fresh database schema...');

    await db.transaction((txn) async {
      final b = txn.batch();

      // ========================================================================
      // SCHEMA METADATA TABLE (for tracking schema changes)
      // ========================================================================
      b.execute('''
        CREATE TABLE _schema_metadata (
          id              INTEGER PRIMARY KEY CHECK (id = 1),
          signature       TEXT NOT NULL,
          created_at      TEXT NOT NULL,
          db_version      INTEGER NOT NULL
        )
      ''');

      // Store current schema signature
      b.insert('_schema_metadata', {
        'id': 1,
        'signature': _schemaSignature,
        'created_at': DateTime.now().toIso8601String(),
        'db_version': _dbVersion,
      });

      // ========================================================================
      // USERS TABLE
      // ========================================================================
      b.execute('''
        CREATE TABLE users (
          id                      TEXT PRIMARY KEY,
          name                    TEXT NOT NULL,
          email                   TEXT NOT NULL,
          phone_number            TEXT,
          profile_pic_url         TEXT,
          profile_pic_local_path  TEXT,
          green_flags             TEXT NOT NULL DEFAULT '[]',
          red_flags               TEXT NOT NULL DEFAULT '[]',
          downloaded              TEXT NOT NULL DEFAULT 'false'
            CHECK (downloaded IN ('true','false'))
        )
      ''');

      // ========================================================================
      // NOTES TABLE
      // ========================================================================
      b.execute('''
        CREATE TABLE notes (
          notes_id          TEXT PRIMARY KEY,
          user_id           TEXT NOT NULL,
          title             TEXT NOT NULL,
          detail            TEXT NOT NULL,
          is_secret         TEXT NOT NULL DEFAULT 'false'
            CHECK (is_secret IN ('true','false')),
          is_synced         TEXT NOT NULL DEFAULT 'false'
            CHECK (is_synced IN ('true','false')),
          last_modified_at  TEXT NOT NULL,
          sync_error        TEXT
        )
      ''');

      // ========================================================================
      // INTEREST PROFILES TABLE
      // ========================================================================
      b.execute('''
        CREATE TABLE interest_profiles (
          profile_id         TEXT PRIMARY KEY,
          user_id            TEXT NOT NULL,
          name               TEXT NOT NULL,
          email              TEXT NOT NULL,
          phone              TEXT NOT NULL,
          gender             TEXT NOT NULL,
          image_url          TEXT,
          image_local_path   TEXT,
          address            TEXT NOT NULL,
          social_links       TEXT NOT NULL DEFAULT '[]',
          is_synced          TEXT NOT NULL DEFAULT 'false'
            CHECK (is_synced IN ('true','false')),
          last_modified_at   TEXT NOT NULL,
          sync_error         TEXT
        )
      ''');

      // ========================================================================
      // AI MESSAGES TABLE - GPT Integration
      // ========================================================================
      b.execute('''
        CREATE TABLE ai_messages (
          message_id          TEXT PRIMARY KEY,
          user_id             TEXT NOT NULL,
          interest_profile_id TEXT NOT NULL,
          text_content        TEXT NOT NULL,
          transcription       TEXT,
          voice_path          TEXT,
          ai_response         TEXT NOT NULL DEFAULT '{}',
          wave_forms          TEXT,
          is_synced           TEXT NOT NULL DEFAULT 'false'
            CHECK (is_synced IN ('true','false')),
          timestamp           TEXT NOT NULL,
          status              TEXT NOT NULL DEFAULT 'sent'
            CHECK (status IN ('sending','sent','failed')),
          sync_error          TEXT,
          FOREIGN KEY (interest_profile_id) REFERENCES interest_profiles(profile_id)
            ON DELETE CASCADE
        )
      ''');

      // ========================================================================
      // ANALYTICS SUMMARIES CACHE TABLE
      // ========================================================================
      b.execute('''
        CREATE TABLE analytics_summaries (
          summary_id          TEXT PRIMARY KEY,
          interest_profile_id TEXT NOT NULL,
          time_filter         TEXT NOT NULL
            CHECK (time_filter IN ('week','month','overall')),
          summary_json        TEXT NOT NULL DEFAULT '{}',
          message_count       INTEGER NOT NULL DEFAULT 0,
          generated_at        TEXT NOT NULL,
          is_stale            TEXT NOT NULL DEFAULT 'false'
            CHECK (is_stale IN ('true','false')),
          UNIQUE(interest_profile_id, time_filter),
          FOREIGN KEY (interest_profile_id) REFERENCES interest_profiles(profile_id)
            ON DELETE CASCADE
        )
      ''');

      // ========================================================================
      // TRUSTED CONTACTS TABLE
      // ========================================================================
      b.execute('''
        CREATE TABLE trusted_contacts (
          contact_id             TEXT PRIMARY KEY,
          user_id                TEXT NOT NULL,
          name                   TEXT NOT NULL,
          phone                  TEXT NOT NULL,
          contact_type           TEXT NOT NULL DEFAULT 'sms'
            CHECK (contact_type IN ('sms','whatsapp','both')),
          share_live_location    TEXT NOT NULL DEFAULT 'false'
            CHECK (share_live_location IN ('true','false')),
          share_interest_profile TEXT NOT NULL DEFAULT 'false'
            CHECK (share_interest_profile IN ('true','false')),
          sos_message            TEXT NOT NULL,
          shareable              TEXT NOT NULL DEFAULT 'true'
            CHECK (shareable IN ('true','false')),
          is_synced              TEXT NOT NULL DEFAULT 'false'
            CHECK (is_synced IN ('true','false')),
          last_modified_at       TEXT NOT NULL,
          sync_error             TEXT,
          UNIQUE(user_id, phone)
        )
      ''');

      // ========================================================================
      // WAKE WORDS TABLE
      // ========================================================================
      b.execute('''
        CREATE TABLE wake_words (
          wake_word_id      TEXT PRIMARY KEY,
          user_id           TEXT NOT NULL,
          text              TEXT NOT NULL,
          audio_path        TEXT,
          audio_url         TEXT,
          category          TEXT NOT NULL
            CHECK (category IN ('sos','evidence')),
          is_synced         TEXT NOT NULL DEFAULT 'false'
            CHECK (is_synced IN ('true','false')),
          last_modified_at  TEXT NOT NULL,
          sync_error        TEXT,
          UNIQUE(user_id, text)
        )
      ''');

      // ========================================================================
      // EVIDENCE TABLE
      // ========================================================================
      b.execute('''
        CREATE TABLE evidence (
          evidence_id       TEXT PRIMARY KEY,
          user_id           TEXT NOT NULL,
          profile_id        TEXT NOT NULL,
          recording_path    TEXT,
          recording_url     TEXT,
          wake_word         TEXT NOT NULL,
          wave_forms        TEXT,
          is_synced         TEXT NOT NULL DEFAULT 'false'
            CHECK (is_synced IN ('true','false')),
          last_modified_at  TEXT NOT NULL,
          sync_error        TEXT
        )
      ''');

      // ========================================================================
      // SOS HISTORY TABLE
      // ========================================================================
      b.execute('''
        CREATE TABLE sos_history (
          sos_id            TEXT PRIMARY KEY,
          user_id           TEXT NOT NULL,
          profile_id        TEXT NOT NULL,
          wake_word         TEXT NOT NULL,
          sent_to           TEXT NOT NULL,
          location_lat      REAL NOT NULL,
          location_lng      REAL NOT NULL,
          location_address  TEXT,
          is_synced         TEXT NOT NULL DEFAULT 'false'
            CHECK (is_synced IN ('true','false')),
          delivered         TEXT NOT NULL DEFAULT 'false'
            CHECK (delivered IN ('true','false')),
          last_modified_at  TEXT NOT NULL,
          sync_error        TEXT
        )
      ''');

      // ========================================================================
      // INDEXES FOR PERFORMANCE
      // ========================================================================

      // Users indexes
      b.execute('CREATE INDEX idx_users_email ON users(email)');

      // Notes indexes
      b.execute('CREATE INDEX idx_notes_user ON notes(user_id)');
      b.execute('CREATE INDEX idx_notes_modified ON notes(last_modified_at)');
      b.execute('CREATE INDEX idx_notes_synced ON notes(is_synced)');
      b.execute(
        'CREATE INDEX idx_notes_user_secret ON notes(user_id, is_secret)',
      );

      // Interest Profiles indexes
      b.execute('CREATE INDEX idx_ip_user ON interest_profiles(user_id)');
      b.execute(
        'CREATE INDEX idx_ip_modified ON interest_profiles(last_modified_at)',
      );
      b.execute('CREATE INDEX idx_ip_synced ON interest_profiles(is_synced)');

      // AI messages indexes (critical for chat performance)
      b.execute(
        'CREATE INDEX idx_ai_msg_profile_time ON ai_messages(interest_profile_id, timestamp DESC)',
      );
      b.execute('CREATE INDEX idx_ai_msg_user ON ai_messages(user_id)');
      b.execute('CREATE INDEX idx_ai_msg_status ON ai_messages(status)');
      b.execute('CREATE INDEX idx_ai_msg_synced ON ai_messages(is_synced)');

      // Analytics summaries indexes
      b.execute(
        'CREATE INDEX idx_analytics_profile_filter ON analytics_summaries(interest_profile_id, time_filter)',
      );
      b.execute(
        'CREATE INDEX idx_analytics_stale ON analytics_summaries(is_stale)',
      );

      // Trusted contacts indexes
      b.execute('CREATE INDEX idx_tc_user ON trusted_contacts(user_id)');
      b.execute(
        'CREATE INDEX idx_tc_user_type ON trusted_contacts(user_id, contact_type)',
      );
      b.execute('CREATE INDEX idx_tc_synced ON trusted_contacts(is_synced)');
      b.execute('CREATE INDEX idx_tc_shareable ON trusted_contacts(shareable)');

      // Wake words indexes
      b.execute('CREATE INDEX idx_ww_user ON wake_words(user_id)');
      b.execute(
        'CREATE INDEX idx_ww_user_cat ON wake_words(user_id, category)',
      );
      b.execute('CREATE INDEX idx_ww_synced ON wake_words(is_synced)');

      // Evidence indexes
      b.execute(
        'CREATE INDEX idx_evd_user_profile ON evidence(user_id, profile_id)',
      );
      b.execute('CREATE INDEX idx_evd_modified ON evidence(last_modified_at)');
      b.execute('CREATE INDEX idx_evd_synced ON evidence(is_synced)');

      // SOS history indexes
      b.execute(
        'CREATE INDEX idx_sos_user_profile ON sos_history(user_id, profile_id)',
      );
      b.execute(
        'CREATE INDEX idx_sos_modified ON sos_history(last_modified_at)',
      );
      b.execute('CREATE INDEX idx_sos_synced ON sos_history(is_synced)');

      await b.commit(noResult: true);
    });

    print('✅ DatabaseHelper: Fresh database schema created successfully');
  }

  // ⭐ NEW: Handle version upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('🔄 DatabaseHelper: Upgrading from v$oldVersion to v$newVersion');

    // For now, if version changes, we force recreation by checking schema signature
    // The _needsSchemaRecreation check will handle this

    // In production, you might want more sophisticated migration logic here
    // For development, the schema signature check is sufficient
  }

  /// Force recreation of database (for development/testing)
  /// Call this method when you want to manually reset the database
  Future<void> forceRecreate() async {
    print('🔄 DatabaseHelper: Manual force recreation requested');

    final dbDir = await getDatabasesPath();
    final path = p.join(dbDir, _dbName);

    await _forceRecreateDatabase(path);

    // Reset internal state
    _db = null;
    _opening = null;

    print(
      '✅ DatabaseHelper: Force recreation complete - next access will create fresh DB',
    );
  }

  /// Delete database (for development/testing)
  /// This is the old method - kept for backward compatibility
  Future<void> deleteDatabase() async {
    await forceRecreate();
  }

  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
    _opening = null;
  }

  // ⭐ NEW: Get current schema info (useful for debugging)
  Future<Map<String, dynamic>> getSchemaInfo() async {
    try {
      final db = await database;

      final result = await db.rawQuery(
        'SELECT signature, created_at, db_version FROM _schema_metadata LIMIT 1',
      );

      if (result.isEmpty) {
        return {
          'signature': 'unknown',
          'created_at': 'unknown',
          'db_version': 0,
        };
      }

      return {
        'signature': result.first['signature'] as String,
        'created_at': result.first['created_at'] as String,
        'db_version': result.first['db_version'] as int,
        'expected_signature': _schemaSignature,
        'matches': result.first['signature'] == _schemaSignature,
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}
