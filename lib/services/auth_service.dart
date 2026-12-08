import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<String?> register({
    required String fullName,
    required String matricNo,
    required String faculty,
    required String programme,
    required String year,
    required String semester,
    required String studentClass,
    required String phone,
    required String email,
    required String password,
    String role = "student",
    String? photoBase64,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await _firestore
          .collection("users")
          .doc(credential.user!.uid)
          .set({
        "uid": credential.user!.uid,
        "fullName": fullName,
        "matricNo": matricNo,
        "faculty": faculty,
        "programme": programme,
        "year": year,
        "semester": semester,
        "class": studentClass,
        "phone": phone,
        "email": email,
        "role": role,
        if (photoBase64 != null) "photoBase64": photoBase64,
        "createdAt": FieldValue.serverTimestamp(),
      });

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String> getRole() async {
    final doc = await _firestore
        .collection("users")
        .doc(currentUser!.uid)
        .get();

    return doc.data()?["role"] ?? "student";
  }

  Future<DocumentSnapshot> getCurrentUserData() async {
    return await _firestore
        .collection("users")
        .doc(currentUser!.uid)
        .get();
  }
}