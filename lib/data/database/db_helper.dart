import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'app_database.dart';

/// =====================================================
/// 🗄️ DB HELPER — Singleton SQLite
/// =====================================================
class DBHelper {
  static Database? _database;

  /// Retourne l'instance unique de la base
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  /// Initialisation de la base de données
  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), AppDatabase.dbName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  /// Création des tables
  static Future<void> _onCreate(Database db, int version) async {
    /// TABLE USERS
    await db.execute('''
      CREATE TABLE ${AppDatabase.usersTable} (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        name     TEXT    NOT NULL,
        email    TEXT    NOT NULL UNIQUE,
        password TEXT    NOT NULL,
        created_at TEXT  NOT NULL
      )
    ''');

    /// TABLE LEDGERS (cahiers)
    await db.execute('''
      CREATE TABLE ${AppDatabase.ledgersTable} (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id     INTEGER NOT NULL,
        name        TEXT    NOT NULL,
        description TEXT,
        color       TEXT    NOT NULL,
        icon        TEXT    NOT NULL,
        created_at  TEXT    NOT NULL,
        FOREIGN KEY (user_id) REFERENCES ${AppDatabase.usersTable}(id)
      )
    ''');

    /// TABLE ENTRIES (écritures)
    await db.execute('''
      CREATE TABLE ${AppDatabase.entriesTable} (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        ledger_id   INTEGER NOT NULL,
        type        TEXT    NOT NULL,
        amount      REAL    NOT NULL,
        description TEXT,
        date        TEXT    NOT NULL,
        FOREIGN KEY (ledger_id) REFERENCES ${AppDatabase.ledgersTable}(id)
      )
    ''');
  }
}
