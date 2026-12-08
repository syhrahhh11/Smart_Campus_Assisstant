import 'package:cloud_firestore/cloud_firestore.dart';

class ClassService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<QuerySnapshot> getClasses() {
    return _firestore
        .collection("classes")
        .orderBy("className")
        .snapshots();
  }

  Future<List<String>> getClassNames() async {
    final snapshot = await _firestore
        .collection("classes")
        .orderBy("className")
        .get();

    return snapshot.docs
        .map((doc) => doc["className"].toString())
        .toList();
  }
}