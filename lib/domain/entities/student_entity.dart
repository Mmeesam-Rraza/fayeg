class StudentEntity {
  final int id;
  final int classId;
  final int rollNumber;
  final String name;
  final String fatherName;
  final String contact;
  final String address;
  final String comments;
  final String colorTag;
  final String photoPath;
  final double? attendancePercentage;
  final String lastUpdated;

  const StudentEntity({
    required this.id,
    required this.classId,
    required this.rollNumber,
    required this.name,
    required this.fatherName,
    required this.contact,
    required this.address,
    required this.comments,
    required this.colorTag,
    required this.photoPath,
    required this.attendancePercentage,
    required this.lastUpdated,
  });
}
