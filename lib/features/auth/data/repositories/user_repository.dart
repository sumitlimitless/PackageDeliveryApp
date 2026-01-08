import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/features/auth/data/models/user_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel(
        uid: doc.id,
        email: doc.data()!['email'] ?? '',
        name: doc.data()!['name'] ?? '',
        role: doc.data()!['role'] ?? 'user',
      );
    }
    return null;
  }

  Future<void> createUser(String uid, String name, String email, String role) async {
    await _firestore.collection('users').doc(uid).set({
      'name': name,
      'email': email,
      'role': role,
    });
  }
}
