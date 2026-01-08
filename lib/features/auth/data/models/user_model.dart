class UserModel {
  final String uid;
  final String email;
  final String name;
  final String role;

  UserModel({required this.uid, required this.email, required this.name, required this.role});

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role,
    };
  }
}
