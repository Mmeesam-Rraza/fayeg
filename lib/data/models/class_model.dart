import '../../domain/entities/class_entity.dart';

class ClassModel extends ClassEntity {
  const ClassModel({
    required super.id,
    required super.name,
    required super.year,
    required super.tutorName,
  });

  factory ClassModel.fromMap(Map<String, Object?> map) {
    return ClassModel(
      id: map['id'] as int,
      name: map['name'] as String,
      year: map['year'] as String,
      tutorName: map['tutor_name'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'year': year,
      'tutor_name': tutorName,
    };
  }
}
