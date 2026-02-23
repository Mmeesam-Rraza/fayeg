import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/class_entity.dart';
import '../../domain/entities/class_stats.dart';
import '../../domain/entities/roll_view.dart';
import '../../domain/entities/student_entity.dart';
import '../../domain/repositories/class_repository.dart';
import '../../domain/repositories/student_repository.dart';
import 'app_providers.dart';

final classesProvider = FutureProvider<List<ClassEntity>>((ref) {
  final repo = ref.read(classRepositoryProvider);
  return repo.getClasses();
});

final classStatsProvider = FutureProvider<List<ClassStats>>((ref) {
  final repo = ref.read(classRepositoryProvider);
  return repo.getAllClassStats();
});

final classStatsByIdProvider =
    FutureProvider.family<ClassStats, int>((ref, classId) {
  final repo = ref.read(classRepositoryProvider);
  return repo.getClassStats(classId);
});

final rollViewsProvider =
    FutureProvider.family<List<RollView>, int>((ref, classId) {
  final repo = ref.read(studentRepositoryProvider);
  return repo.getRollViews(classId);
});

final studentProvider = FutureProvider.family<StudentEntity?, StudentKey>(
  (ref, key) {
    final repo = ref.read(studentRepositoryProvider);
    return repo.getStudent(key.classId, key.rollNumber);
  },
);

final searchQueryProvider = StateProvider<String>((ref) => '');

final studentSearchProvider =
    FutureProvider.family<List<StudentEntity>, String>((ref, query) {
  final repo = ref.read(studentRepositoryProvider);
  if (query.isEmpty) {
    return Future.value([]);
  }
  return repo.searchStudents(query);
});

class StudentKey {
  final int classId;
  final int rollNumber;

  const StudentKey(this.classId, this.rollNumber);
}
