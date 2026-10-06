import 'package:sqflite/sqflite.dart' hide DatabaseException;
import 'package:path/path.dart';
import 'app_database.dart';
import '../../core/exceptions.dart';
import '../../core/logger_service.dart';

/// Helper de gestion de la base de données SQLite.
class DBHelper {
  static const _tag = 'DBHelper';
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    try {
      _database = await _initDB();
      return _database!;
    } catch (e, st) {
      LoggerService.instance.error('database init failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur d'initialisation de la base de données", stackTrace: st);
    }
  }

  static Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), AppDatabase.dbName);
    return await openDatabase(
      path,
      version: 9,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE ${AppDatabase.usersTable} (
          id       INTEGER PRIMARY KEY AUTOINCREMENT,
          name     TEXT    NOT NULL,
          phone    TEXT,
          email    TEXT,
          password TEXT    NOT NULL,
          created_at TEXT  NOT NULL,
          role     TEXT    NOT NULL DEFAULT 'user',
          is_pro   INTEGER DEFAULT 0,
          country_code TEXT,
          currency_code TEXT,
          avatar_url TEXT,
          last_login_at TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE ${AppDatabase.ledgersTable} (
          id          INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id     INTEGER NOT NULL,
          name        TEXT    NOT NULL,
          description TEXT,
          color       TEXT    NOT NULL,
          icon        TEXT    NOT NULL,
          created_at  TEXT    NOT NULL,
          budget      REAL,
          is_archived INTEGER DEFAULT 0,
          updated_at  TEXT,
          FOREIGN KEY (user_id) REFERENCES ${AppDatabase.usersTable}(id)
        )
      ''');

      await db.execute('''
        CREATE TABLE ${AppDatabase.entriesTable} (
          id           INTEGER PRIMARY KEY AUTOINCREMENT,
          ledger_id    INTEGER NOT NULL,
          type         TEXT    NOT NULL,
          amount       REAL    NOT NULL,
          description  TEXT,
          category     TEXT,
          date         TEXT    NOT NULL,
          is_recurring INTEGER DEFAULT 0,
          frequency    TEXT,
          updated_at   TEXT,
          payment_method TEXT,
          is_archived  INTEGER DEFAULT 0,
          FOREIGN KEY (ledger_id) REFERENCES ${AppDatabase.ledgersTable}(id)
        )
      ''');

      await db.execute('''
        CREATE TABLE ${AppDatabase.redeemCodesTable} (
          id         INTEGER PRIMARY KEY AUTOINCREMENT,
          code       TEXT    NOT NULL UNIQUE,
          value      INTEGER NOT NULL,
          used_by    INTEGER,
          created_by INTEGER NOT NULL,
          created_at TEXT    NOT NULL,
          FOREIGN KEY (used_by) REFERENCES ${AppDatabase.usersTable}(id),
          FOREIGN KEY (created_by) REFERENCES ${AppDatabase.usersTable}(id)
        )
      ''');
    } catch (e, st) {
      LoggerService.instance.error('_onCreate failed', tag: _tag, error: e, stackTrace: st);
      rethrow;
    }
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    try {
      if (oldVersion < 2) {
        await db.execute('ALTER TABLE ${AppDatabase.ledgersTable} ADD COLUMN budget REAL');
        await db.execute('ALTER TABLE ${AppDatabase.entriesTable} ADD COLUMN is_recurring INTEGER DEFAULT 0');
        await db.execute('ALTER TABLE ${AppDatabase.entriesTable} ADD COLUMN frequency TEXT');
      }
      if (oldVersion < 3) {
        await db.execute('ALTER TABLE ${AppDatabase.usersTable} ADD COLUMN role TEXT NOT NULL DEFAULT \'user\'');
      }
      if (oldVersion < 4) {
        await db.execute('''
          CREATE TABLE ${AppDatabase.redeemCodesTable} (
            id         INTEGER PRIMARY KEY AUTOINCREMENT,
            code       TEXT    NOT NULL UNIQUE,
            value      INTEGER NOT NULL,
            used_by    INTEGER,
            created_by INTEGER NOT NULL,
            created_at TEXT    NOT NULL,
            FOREIGN KEY (used_by) REFERENCES ${AppDatabase.usersTable}(id),
            FOREIGN KEY (created_by) REFERENCES ${AppDatabase.usersTable}(id)
          )
        ''');
      }
      if (oldVersion < 5) {
        await db.execute('ALTER TABLE ${AppDatabase.usersTable} ADD COLUMN is_pro INTEGER DEFAULT 0');
      }
      if (oldVersion < 6) {
        await db.execute('ALTER TABLE ${AppDatabase.entriesTable} ADD COLUMN category TEXT');
      }
      if (oldVersion < 7) {
        await db.execute('ALTER TABLE ${AppDatabase.usersTable} ADD COLUMN country_code TEXT');
        await db.execute('ALTER TABLE ${AppDatabase.usersTable} ADD COLUMN currency_code TEXT');
      }
      if (oldVersion < 8) {
        await db.execute('ALTER TABLE ${AppDatabase.usersTable} ADD COLUMN phone TEXT');
        final existing = await db.query(AppDatabase.usersTable);
        for (int i = 0; i < existing.length; i++) {
          final id = existing[i]['id'] as int;
          final email = existing[i]['email'] as String? ?? '';
          final localPart = email.contains('@') ? email.split('@').first.replaceAll(RegExp(r'[^0-9]'), '') : '';
          final phone = localPart.length >= 8 ? '+$localPart' : '+216${(10000000 + i).toString().padLeft(8, '0')}';
          await db.update(AppDatabase.usersTable, {'phone': phone}, where: 'id = ?', whereArgs: [id]);
        }
        await db.execute('CREATE UNIQUE INDEX IF NOT EXISTS idx_users_phone ON ${AppDatabase.usersTable}(phone)');
      }
      if (oldVersion < 9) {
        await db.execute('ALTER TABLE ${AppDatabase.usersTable} ADD COLUMN avatar_url TEXT');
        await db.execute('ALTER TABLE ${AppDatabase.usersTable} ADD COLUMN last_login_at TEXT');
        await db.execute('ALTER TABLE ${AppDatabase.ledgersTable} ADD COLUMN is_archived INTEGER DEFAULT 0');
        await db.execute('ALTER TABLE ${AppDatabase.ledgersTable} ADD COLUMN updated_at TEXT');
        await db.execute('ALTER TABLE ${AppDatabase.entriesTable} ADD COLUMN updated_at TEXT');
        await db.execute('ALTER TABLE ${AppDatabase.entriesTable} ADD COLUMN payment_method TEXT');
        await db.execute('ALTER TABLE ${AppDatabase.entriesTable} ADD COLUMN is_archived INTEGER DEFAULT 0');
      }
    } catch (e, st) {
      LoggerService.instance.error('_onUpgrade failed', tag: _tag, error: e, stackTrace: st);
      rethrow;
    }
  }
}
