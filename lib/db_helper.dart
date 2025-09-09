import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'geo_note.dart';

class DBHelper {
  static Future<Database> _openDB() async {
    return openDatabase(
      (await getDatabasesPath() + '/geo_notes.db'),
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            description TEXT,
            latitude REAL,
            longitude REAL
          )
        ''');
      },
      version: 1,
    );
  }

  static Future<void> insertNote(GeoNote note) async {
    final db = await _openDB();
    await db.insert('notes', note.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<GeoNote>> getNotes() async {
    final db = await _openDB();
    final List<Map<String, dynamic>> maps = await db.query('notes');
    return List.generate(maps.length, (i) => GeoNote.fromMap(maps[i]));
  }

  static Future<void> deleteNote(int? id) async {
    final db = await _openDB();
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
