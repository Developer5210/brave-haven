import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'brave_haven.db';
  static const _dbVersion = 1;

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

  Future<void> _ensureReady() => _ready.future;

  Future<Database> _open() async {
    final dbDir = await getDatabasesPath();
    final path = p.join(dbDir, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.transaction((txn) async {
      final b = txn.batch();

      // Notes
      b.execute('''
        CREATE TABLE IF NOT EXISTS notes (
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

      // Users (single row)
      b.execute('''
        CREATE TABLE IF NOT EXISTS users (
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

      // Interest Profiles
      b.execute('''
        CREATE TABLE IF NOT EXISTS interest_profiles (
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
          last_modified_at   TEXT NOT NULL, -- UTC ISO-8601
          sync_error         TEXT
        )
      ''');

      // Ai Messages
      b.execute('''
        CREATE TABLE IF NOT EXISTS ai_messages (
          message_id          TEXT PRIMARY KEY,
          user_id             TEXT NOT NULL,
          interest_profile_id TEXT NOT NULL,
          request_json        TEXT NOT NULL DEFAULT '{}',
          response_json       TEXT NOT NULL DEFAULT '{}',
          wave_forms_json     TEXT NOT NULL DEFAULT '[]',
          is_synced           TEXT NOT NULL DEFAULT 'false'
            CHECK (is_synced IN ('true','false')),
          last_modified_at    TEXT NOT NULL,
          status              TEXT NOT NULL,
          sync_error          TEXT
        )
      ''');

      // Trusted Contacts
      b.execute('''
        CREATE TABLE IF NOT EXISTS trusted_contacts (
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
          is_synced              TEXT NOT NULL DEFAULT 'false'
            CHECK (is_synced IN ('true','false')),
          last_modified_at       TEXT NOT NULL,
          sync_error             TEXT,
          UNIQUE(user_id, phone) -- prevent dup contacts per user
        )
      ''');

      // Wake Words
      b.execute('''
        CREATE TABLE IF NOT EXISTS wake_words (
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
          UNIQUE(user_id, text) -- prevent duplicates per user
        )
      ''');

      // Evidence
      b.execute('''
        CREATE TABLE IF NOT EXISTS evidence (
          evidence_id       TEXT PRIMARY KEY,
          user_id           TEXT NOT NULL,
          profile_id        TEXT NOT NULL,
          recording_path    TEXT,
          recording_url     TEXT,
          wake_word         TEXT NOT NULL,
          wave_forms        TEXT, -- nullable JSON/text
          is_synced         TEXT NOT NULL DEFAULT 'false'
            CHECK (is_synced IN ('true','false')),
          last_modified_at  TEXT NOT NULL,
          sync_error        TEXT
        )
      ''');

      // SOS History
      b.execute('''
        CREATE TABLE IF NOT EXISTS sos_history (
          sos_id            TEXT PRIMARY KEY,
          user_id           TEXT NOT NULL,
          profile_id        TEXT NOT NULL,
          message           TEXT NOT NULL,
          wake_word         TEXT NOT NULL,
          sent_to           TEXT NOT NULL, -- CSV/JSON list of recipients
          location_lat      REAL NOT NULL, -- latitude
          location_lng      REAL NOT NULL, -- longitude
          location_address  TEXT,          -- location address (optional)
          is_synced         TEXT NOT NULL DEFAULT 'false'
            CHECK (is_synced IN ('true','false')),
          delivered         TEXT NOT NULL DEFAULT 'false'
            CHECK (delivered IN ('true','false')),
          last_modified_at  TEXT NOT NULL,
          sync_error        TEXT
        )
      ''');

      // Indexes
      b.execute('CREATE INDEX IF NOT EXISTS idx_notes_user ON notes(user_id)');
      b.execute(
        'CREATE INDEX IF NOT EXISTS idx_notes_modified ON notes(last_modified_at)',
      );
      b.execute(
        'CREATE INDEX IF NOT EXISTS idx_notes_synced ON notes(is_synced)',
      );
      b.execute(
        'CREATE INDEX IF NOT EXISTS idx_notes_user_secret ON notes(user_id, is_secret)',
      );
      b.execute(
        'CREATE INDEX IF NOT EXISTS idx_ip_user          ON interest_profiles(user_id)',
      );
      b.execute(
        'CREATE INDEX IF NOT EXISTS idx_ip_modified      ON interest_profiles(last_modified_at)',
      );
      b.execute(
        'CREATE INDEX IF NOT EXISTS idx_j_user_profile   ON ai_messages(user_id, interest_profile_id, last_modified_at)',
      );
      b.execute(
        'CREATE INDEX IF NOT EXISTS idx_tc_user_type     ON trusted_contacts(user_id, contact_type)',
      );
      b.execute(
        'CREATE INDEX IF NOT EXISTS idx_ww_user_cat_txt  ON wake_words(user_id, category, text)',
      );
      b.execute(
        'CREATE INDEX IF NOT EXISTS idx_evd_user_profile ON evidence(user_id, profile_id, last_modified_at)',
      );
      b.execute(
        'CREATE INDEX IF NOT EXISTS idx_sos_user_profile ON sos_history(user_id, profile_id, last_modified_at)',
      );

      await b.commit(noResult: true);
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // No-op for fresh install; keep for future migrations.
  }

  // Add this method to DatabaseHelper class
  Future<void> addMissingColumns() async {
    final db = await database;
    try {
      // Try to add interest_profiles column if it doesn't exist
      await db.execute(
        'ALTER TABLE interest_profiles ADD COLUMN image_local_path TEXT',
      );
    } catch (e) {
      // Column already exists, ignore error
    }

    try {
      // Try to add users column if it doesn't exist
      await db.execute(
        'ALTER TABLE users ADD COLUMN profile_pic_local_path TEXT',
      );
    } catch (e) {
      // Column already exists, ignore error
    }
  }

  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
    // Allow reopening after close.
    _opening = null;
  }
}
