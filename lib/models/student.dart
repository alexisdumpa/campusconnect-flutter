class Student {
  final int id;
  final String name;
  final String email;
  final String course;
  final int yearLevel;
  final String? studentNumber;

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.course,
    required this.yearLevel,
    this.studentNumber,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      course: json['course'] as String,
      yearLevel: json['year_level'] as int,
      studentNumber: json['student_number'] as String?,
    );
  }
}
