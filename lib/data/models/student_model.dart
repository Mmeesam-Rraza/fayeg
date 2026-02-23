import '../../domain/entities/student_entity.dart';

class StudentModel extends StudentEntity {
  const StudentModel({
    required super.id,
    required super.classId,
    required super.rollNumber,
    required super.name,
    required super.fatherName,
    required super.contact,
    required super.address,
    required super.comments,
    required super.colorTag,
    required super.photoPath,
    required super.attendancePercentage,
    required super.lastUpdated,
  });

  factory StudentModel.fromMap(Map<String, Object?> map) {
    return StudentModel(
      id: map['id'] as int,
      classId: map['class_id'] as int,
      rollNumber: map['roll_number'] as int,
      name: map['name'] as String? ?? '',
      fatherName: map['father_name'] as String? ?? '',
      contact: map['contact'] as String? ?? '',
      address: map['address'] as String? ?? '',
      comments: map['comments'] as String? ?? '',
      colorTag: map['color_tag'] as String? ?? '',
      photoPath: map['photo_path'] as String? ?? '',
      attendancePercentage: (map['attendance_percentage'] as num?)?.toDouble(),
      lastUpdated: map['last_updated'] as String? ?? '',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'class_id': classId,
      'roll_number': rollNumber,
      'name': name,
      'father_name': fatherName,
      'contact': contact,
      'address': address,
      'comments': comments,
      'color_tag': colorTag,
      'photo_path': photoPath,
      'attendance_percentage': attendancePercentage,
      'last_updated': lastUpdated,
    };
  }
}
