// ============================================================
//  DATABASE — lib/db/database_helper.dart
//  Singleton that manages the SQLite database lifecycle.
//  All raw SQL lives here — no business logic.
// ============================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note_model.dart';

class DatabaseHelper {
  // ── Singleton boilerplate ────────────────────────────────
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;

  static Database? _database;

  // ── Constants ────────────────────────────────────────────
  static const String _dbName    = 'notes.db';
  static const int    _dbVersion = 1;
  static const String _table     = 'notes';

  // ── Database accessor ────────────────────────────────────
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path   = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_table (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        title      TEXT    NOT NULL,
        content    TEXT    NOT NULL,
        color      TEXT    NOT NULL DEFAULT '#FFFFFF',
        created_at TEXT    NOT NULL,
        updated_at TEXT    NOT NULL
      )
    ''');
  }

  // Room for future migrations
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {}

  // ── CRUD operations ──────────────────────────────────────

  /// INSERT — returns the new row id.
  Future<int> insert(Note note) async {
    final db = await database;
    return db.insert(
      _table,
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// SELECT ALL — ordered newest first.
  Future<List<Map<String, dynamic>>> fetchAll() async {
    final db = await database;
    return db.query(_table, orderBy: 'updated_at DESC');
  }

  /// SELECT ONE by id.
  Future<Map<String, dynamic>?> fetchById(int id) async {
    final db = await database;
    final rows = await db.query(_table, where: 'id = ?', whereArgs: [id]);
    return rows.isNotEmpty ? rows.first : null;
  }

  /// SEARCH by title or content.
  Future<List<Map<String, dynamic>>> search(String query) async {
    final db  = await database;
    final q   = '%$query%';
    return db.query(
      _table,
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: [q, q],
      orderBy: 'updated_at DESC',
    );
  }

  /// UPDATE — returns number of affected rows.
  Future<int> update(Note note) async {
    final db = await database;
    return db.update(
      _table,
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  /// DELETE — returns number of affected rows.
  Future<int> delete(int id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  /// DELETE ALL.
  Future<int> deleteAll() async {
    final db = await database;
    return db.delete(_table);
  }

  /// Close the database (call on app dispose if needed).
  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
