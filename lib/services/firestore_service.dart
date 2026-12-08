import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // USERS

  Stream<QuerySnapshot> getUsers() {
    return firestore
        .collection('users')
        .orderBy('fullName')
        .snapshots();
  }

  Future<void> addUser(Map<String, dynamic> data) async {
    await firestore.collection('users').add({
      ...data,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateUser(
      String id,
      Map<String, dynamic> data,
      ) async {
    await firestore.collection('users').doc(id).update(data);
  }

  Future<void> deleteUser(String id) async {
    await firestore.collection('users').doc(id).delete();
  }

  Future<DocumentSnapshot> getUser(String id) async {
    return firestore.collection('users').doc(id).get();
  }

  // ASSIGNMENTS
  Stream<QuerySnapshot> getAssignments() {
    return firestore.collection('assignments').snapshots();
  }

  Future<void> addAssignment(Map<String, dynamic> data) async {
    await firestore.collection('assignments').add(data);
  }

  Future<void> updateAssignment(String id, Map<String, dynamic> data) async {
    await firestore.collection('assignments').doc(id).update(data);
  }

  Future<void> deleteAssignment(String id) async {
    await firestore.collection('assignments').doc(id).delete();
  }

  // ANNOUNCEMENTS
  Stream<QuerySnapshot> getAnnouncements() {
    return firestore.collection('announcements').snapshots();
  }

  Future<void> addAnnouncement(Map<String, dynamic> data) async {
    await firestore.collection('announcements').add(data);
  }

  Future<void> deleteAnnouncement(String id) async {
    await firestore.collection('announcements').doc(id).delete();
  }

  // EVENTS
  Stream<QuerySnapshot> getEvents() {
    return firestore.collection('events').snapshots();
  }

  Future<void> addEvent(Map<String, dynamic> data) async {
    await firestore.collection('events').add(data);
  }

  // TIMETABLE
  Stream<QuerySnapshot> getTimetable() {
    return firestore.collection('timetable').snapshots();
  }

  Future<void> addTimetable(Map<String, dynamic> data) async {
    await firestore.collection('timetable').add(data);
  }

  // BUS
  Stream<QuerySnapshot> getBusSchedule() {
    return firestore.collection('bus_schedule').snapshots();
  }
}