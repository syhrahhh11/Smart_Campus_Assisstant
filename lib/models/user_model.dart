class UserModel {
  final String uid;
  final String fullName;
  final String matricNo;
  final String faculty;
  final String phone;
  final String email;
  final String role;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.matricNo,
    required this.faculty,
    required this.phone,
    required this.email,
    required this.role,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map["uid"],
      fullName: map["fullName"],
      matricNo: map["matricNo"],
      faculty: map["faculty"],
      phone: map["phone"],
      email: map["email"],
      role: map["role"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "uid": uid,
      "fullName": fullName,
      "matricNo": matricNo,
      "faculty": faculty,
      "phone": phone,
      "email": email,
      "role": role,
    };
  }
}