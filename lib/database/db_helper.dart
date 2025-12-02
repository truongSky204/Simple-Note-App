// lib/database/db_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/note.dart';

class DatabaseHelper {
  // --- Singleton pattern ---
  // 1 instance duy nhất cho toàn app
  DatabaseHelper._init();
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  // getter cho Database
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('notes.db');
    return _database!;
  }

  // --- Khởi tạo DB ---
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();        // thư mục mặc định của sqflite
    final path = join(dbPath, fileName);            // ghép path + file

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Tạo bảng lần đầu
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
  }

  //========================
  // Step 4: CRUD Methods
  //========================

  // CREATE
  Future<int> create(Note note) async {
    final db = await database;
    return await db.insert('notes', note.toMap());
  }

  // READ ALL
  Future<List<Note>> readAll() async {
    final db = await database;
    final maps = await db.query(
      'notes',
      orderBy: 'updatedAt DESC',
    );

    return maps.map((m) => Note.fromMap(m)).toList();
  }

  // UPDATE
  Future<int> update(Note note) async {
    final db = await database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  // DELETE
  Future<int> delete(int id) async {
    final db = await database;
    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Đóng DB khi cần
  Future close() async {
    final db = await database;
    db.close();
  }
}
