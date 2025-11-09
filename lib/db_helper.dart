import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static const _dbName = 'tasks.db';
  static const _dbVersion = 1;
  static const table = 'tasks';

  // Membuka koneksi database (Singleton pattern sederhana)
  static Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        // Menggunakan multiline string agar SQL lebih rapi
        await db.execute('''
          CREATE TABLE $table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT,
            isCompleted INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  static Future<List<Map<String, dynamic>>> searchTasks(
      String keyword, int limit, int offset) async {
    final db = await _open();
    return await db.query(
      table,
      where: 'title LIKE ?',
      whereArgs: ['%$keyword%'], // Mencari yang mengandung kata kunci
      orderBy: 'id DESC',
      limit: limit,
      offset: offset,
    );
  }

  // Menghitung total data (untuk keperluan pagination)
  static Future<int> countTasks(String keyword) async {
    final db = await _open();
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $table WHERE title LIKE ?',
      ['%$keyword%'],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // --- CRUD Operations ---

  // Create
  static Future<int> insert(Map<String, dynamic> task) async {
    final db = await _open();
    return await db.insert(table, task);
  }

  // Read (All)
  static Future<List<Map<String, dynamic>>> getAll() async {
    final db = await _open();
    return await db.query(table, orderBy: 'id DESC');
  }

  // Update
  static Future<int> update(int id, Map<String, dynamic> data) async {
    final db = await _open();
    return await db.update(table, data, where: 'id = ?', whereArgs: [id]);
  }

  // Delete
  static Future<int> delete(int id) async {
    final db = await _open();
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}