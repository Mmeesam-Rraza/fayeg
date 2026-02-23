import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const _dbName = 'ev_student_manager.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) {
      return existing;
    }
    final db = await _open();
    _db = db;
    return db;
  }

  Future<Database> _open() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final String path = '${dir.path}${Platform.pathSeparator}$_dbName';
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await _createTables(db);
        await _seedInitialData(db);
      },
    );
  }

  Future<String> databasePath() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    return '${dir.path}${Platform.pathSeparator}$_dbName';
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE classes (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        year TEXT NOT NULL,
        tutor_name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE roll_numbers (
        id INTEGER PRIMARY KEY,
        class_id INTEGER NOT NULL,
        roll_number INTEGER NOT NULL,
        FOREIGN KEY(class_id) REFERENCES classes(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY,
        class_id INTEGER NOT NULL,
        roll_number INTEGER NOT NULL,
        name TEXT,
        father_name TEXT,
        contact TEXT,
        address TEXT,
        comments TEXT,
        color_tag TEXT,
        photo_path TEXT,
        attendance_percentage REAL,
        last_updated TEXT,
        FOREIGN KEY(class_id) REFERENCES classes(id)
      )
    ''');

    await db.execute(
      'CREATE UNIQUE INDEX idx_students_class_roll ON students(class_id, roll_number)',
    );
  }

  Future<void> _seedInitialData(Database db) async {
    final classes = [
      {'id': 1, 'name': 'FE-1', 'year': 'First Year', 'tutor_name': ''},
      {'id': 2, 'name': 'FE-2', 'year': 'First Year', 'tutor_name': ''},
      {'id': 3, 'name': 'FE-3', 'year': 'First Year', 'tutor_name': ''},
      {'id': 4, 'name': 'FE-4', 'year': 'First Year', 'tutor_name': ''},
      {'id': 5, 'name': 'SE-1', 'year': 'Second Year', 'tutor_name': ''},
      {'id': 6, 'name': 'SE-2', 'year': 'Second Year', 'tutor_name': ''},
      {'id': 7, 'name': 'SE-3', 'year': 'Second Year', 'tutor_name': ''},
      {'id': 8, 'name': 'SE-4', 'year': 'Second Year', 'tutor_name': ''},
      {'id': 9, 'name': 'DE-1', 'year': 'Third Year', 'tutor_name': ''},
      {'id': 10, 'name': 'DE-2', 'year': 'Third Year', 'tutor_name': ''},
      {'id': 11, 'name': 'DE-3', 'year': 'Third Year', 'tutor_name': ''},
      {'id': 12, 'name': 'DE-4', 'year': 'Third Year', 'tutor_name': ''},
    ];

    final batch = db.batch();
    for (final item in classes) {
      batch.insert('classes', item);
    }

    int rollId = 1;
    for (final classItem in classes) {
      final classId = classItem['id'] as int;
      for (int roll = 1; roll <= 55; roll++) {
        batch.insert('roll_numbers', {
          'id': rollId,
          'class_id': classId,
          'roll_number': roll,
        });
        rollId += 1;
      }
    }

    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}
