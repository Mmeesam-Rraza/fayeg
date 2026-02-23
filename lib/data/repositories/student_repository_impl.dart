import 'package:sqflite/sqflite.dart';

import '../../domain/entities/roll_view.dart';
import '../../domain/entities/student_entity.dart';
import '../../domain/repositories/student_repository.dart';
import '../db/app_database.dart';
import '../models/student_model.dart';

class StudentRepositoryImpl implements StudentRepository {
  final AppDatabase _database;

  StudentRepositoryImpl(this._database);

  @override
  Future<List<RollView>> getRollViews(int classId) async {
    final db = await _database.database;
    final rows = await db.rawQuery('''
      SELECT r.roll_number as rollNumber,
             r.class_id as classId,
             s.name as name,
             s.color_tag as colorTag,
             s.photo_path as photoPath
      FROM roll_numbers r
      LEFT JOIN students s
        ON r.class_id = s.class_id AND r.roll_number = s.roll_number
      WHERE r.class_id = ?
      ORDER BY r.roll_number ASC
    ''', [classId]);
    return rows
        .map(
          (row) => RollView(
            rollNumber: row['rollNumber'] as int,
            classId: row['classId'] as int,
            name: row['name'] as String? ?? '',
            colorTag: row['colorTag'] as String? ?? '',
            photoPath: row['photoPath'] as String? ?? '',
          ),
        )
        .toList();
  }

  @override
  Future<StudentEntity?> getStudent(int classId, int rollNumber) async {
    final db = await _database.database;
    final rows = await db.query(
      'students',
      where: 'class_id = ? AND roll_number = ?',
      whereArgs: [classId, rollNumber],
    );
    if (rows.isEmpty) {
      return null;
    }
    return StudentModel.fromMap(rows.first);
  }

  @override
  Future<void> upsertStudent(StudentEntity student) async {
    final db = await _database.database;
    final existing = await db.query(
      'students',
      where: 'class_id = ? AND roll_number = ?',
      whereArgs: [student.classId, student.rollNumber],
    );
    if (existing.isEmpty) {
      final map = StudentModel(
        id: 0,
        classId: student.classId,
        rollNumber: student.rollNumber,
        name: student.name,
        fatherName: student.fatherName,
        contact: student.contact,
        address: student.address,
        comments: student.comments,
        colorTag: student.colorTag,
        photoPath: student.photoPath,
        attendancePercentage: student.attendancePercentage,
        lastUpdated: student.lastUpdated,
      ).toMap();
      map.remove('id');
      await db.insert('students', map);
    } else {
      await db.update(
        'students',
        StudentModel(
          id: existing.first['id'] as int,
          classId: student.classId,
          rollNumber: student.rollNumber,
          name: student.name,
          fatherName: student.fatherName,
          contact: student.contact,
          address: student.address,
          comments: student.comments,
          colorTag: student.colorTag,
          photoPath: student.photoPath,
          attendancePercentage: student.attendancePercentage,
          lastUpdated: student.lastUpdated,
        ).toMap(),
        where: 'class_id = ? AND roll_number = ?',
        whereArgs: [student.classId, student.rollNumber],
      );
    }
  }

  @override
  Future<void> clearStudent(int classId, int rollNumber) async {
    final db = await _database.database;
    await db.delete(
      'students',
      where: 'class_id = ? AND roll_number = ?',
      whereArgs: [classId, rollNumber],
    );
  }

  @override
  Future<List<StudentEntity>> searchStudents(String query) async {
    final db = await _database.database;
    final rows = await db.query(
      'students',
      where:
          'name LIKE ? OR roll_number LIKE ? OR class_id IN (SELECT id FROM classes WHERE name LIKE ?)',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
    return rows.map(StudentModel.fromMap).toList();
  }
}
