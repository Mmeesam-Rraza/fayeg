import '../entities/class_entity.dart';
import '../entities/class_stats.dart';

abstract class ClassRepository {
  Future<List<ClassEntity>> getClasses();
  Future<void> updateTutorName(int classId, String tutorName);
  Future<ClassStats> getClassStats(int classId);
  Future<List<ClassStats>> getAllClassStats();
}
