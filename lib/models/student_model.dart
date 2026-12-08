class StudentModel {
  final String id;
  final String fullName;
  final String matricNo;
  final String faculty;
  final String programme;
  final String year;
  final String semester;
  final String studentClass;
  final String phone;
  final String email;
  final String role;

  StudentModel({
    required this.id,
    required this.fullName,
    required this.matricNo,
    required this.faculty,
    required this.programme,
    required this.year,
    required this.semester,
    required this.studentClass,
    required this.phone,
    required this.email,
    required this.role,
  });

  factory StudentModel.fromMap(
      Map<String, dynamic> map,
      String documentId,
      ) {
    return StudentModel(
      id: documentId,
      fullName: map['fullName'] ?? '',
      matricNo: map['matricNo'] ?? '',
      faculty: map['faculty'] ?? '',
      programme: map['programme'] ?? '',
      year: map['year'] ?? '',
      semester: map['semester'] ?? '',
      studentClass: map['class'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'student',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'matricNo': matricNo,
      'faculty': faculty,
      'programme': programme,
      'year': year,
      'semester': semester,
      'class': studentClass,
      'phone': phone,
      'email': email,
      'role': role,
    };
  }
}