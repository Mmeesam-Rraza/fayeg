import 'package:sqflite/sqflite.dart';

import '../../domain/entities/class_entity.dart';
import '../../domain/entities/class_stats.dart';
import '../../domain/repositories/class_repository.dart';
import '../db/app_database.dart';
import '../models/class_model.dart';

class ClassRepositoryImpl implements ClassRepository {
  final AppDatabase _database;

  ClassRepositoryImpl(this._database);

  @override
  Future<List<ClassEntity>> getClasses() async {
    final db = await _database.database;
    final rows = await db.query('classes', orderBy: 'id ASC');
    return rows.map(ClassModel.fromMap).toList();
  }

  @override
  Future<void> updateTutorName(int classId, String tutorName) async {
    final db = await _database.database;
    await db.update(
      'classes',
      {'tutor_name': tutorName},
      where: 'id = ?',
      whereArgs: [classId],
    );
  }

  @override
  Future<ClassStats> getClassStats(int classId) async {
    final db = await _database.database;
    final rows = await db.rawQuery('''
      SELECT 
        COUNT(*) as total,
        SUM(CASE WHEN color_tag = 'Red' THEN 1 ELSE 0 END) as red,
        SUM(CASE WHEN color_tag = 'Yellow' THEN 1 ELSE 0 END) as yellow,
        SUM(CASE WHEN color_tag = 'Green' THEN 1 ELSE 0 END) as green
      FROM students
      WHERE class_id = ?
    ''', [classId]);
    final row = rows.first;
    return ClassStats(
      classId: classId,
      total: (row['total'] as int?) ?? 0,
      red: (row['red'] as int?) ?? 0,
      yellow: (row['yellow'] as int?) ?? 0,
      green: (row['green'] as int?) ?? 0,
    );
  }

  @override
  Future<List<ClassStats>> getAllClassStats() async {
    final db = await _database.database;
    final rows = await db.rawQuery('''
      SELECT 
        class_id as classId,
        COUNT(*) as total,
        SUM(CASE WHEN color_tag = 'Red' THEN 1 ELSE 0 END) as red,
        SUM(CASE WHEN color_tag = 'Yellow' THEN 1 ELSE 0 END) as yellow,
        SUM(CASE WHEN color_tag = 'Green' THEN 1 ELSE 0 END) as green
      FROM students
      GROUP BY class_id
    ''');
    return rows
        .map(
          (row) => ClassStats(
            classId: row['classId'] as int,
            total: (row['total'] as int?) ?? 0,
            red: (row['red'] as int?) ?? 0,
            yellow: (row['yellow'] as int?) ?? 0,
            green: (row['green'] as int?) ?? 0,
          ),
        )
        .toList();
  }
}
