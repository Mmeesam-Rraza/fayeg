class ClassScreenArgs {
  final int classId;
  final String className;
  final String year;
  final String tutorName;

  const ClassScreenArgs({
    required this.classId,
    required this.className,
    required this.year,
    required this.tutorName,
  });
}

class StudentDetailArgs {
  final int classId;
  final int rollNumber;
  final String className;
  final String year;
  final String tutorName;

  const StudentDetailArgs({
    required this.classId,
    required this.rollNumber,
    required this.className,
    required this.year,
    required this.tutorName,
  });
}
