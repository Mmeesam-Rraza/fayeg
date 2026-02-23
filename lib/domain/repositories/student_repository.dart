import '../entities/roll_view.dart';
import '../entities/student_entity.dart';

abstract class StudentRepository {
  Future<List<RollView>> getRollViews(int classId);
  Future<StudentEntity?> getStudent(int classId, int rollNumber);
  Future<void> upsertStudent(StudentEntity student);
  Future<void> clearStudent(int classId, int rollNumber);
  Future<List<StudentEntity>> searchStudents(String query);
}
