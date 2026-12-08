import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../config/app_colors.dart';
import '../../config/rainbow_background.dart';
import '../../widgets/student_drawer.dart';

class EventScreen extends StatefulWidget {
  const EventScreen({super.key});

  @override
  State<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends State<EventScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  Future<void> joinEvent(String eventId, String title, String date) async {
    final user = auth.currentUser;
    if (user == null) return;

    final docId = "${user.uid}_$eventId";

    await firestore.collection("event_participants").doc(docId).set({
      "studentId": user.uid,
      "eventId": eventId,
      "eventTitle": title,
      "eventDate": date,
      "joinedAt": FieldValue.serverTimestamp(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        content: Text("Successfully joined $title"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = auth.currentUser?.uid;

    return Scaffold(
      drawer: const StudentDrawer(),
      appBar: AppBar(
        title: const Text("Campus Events"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
      ),
      body: RainbowBackground(
        child: StreamBuilder<QuerySnapshot>(
          stream: firestore
              .collection("events")
              .orderBy("createdAt", descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  "No events available.",
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            final events = snapshot.data!.docs;

            return StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection("event_participants")
                  .where("studentId", isEqualTo: uid)
                  .snapshots(),
              builder: (context, joinedSnapshot) {
                final joinedEventIds = <String>{};

                if (joinedSnapshot.hasData) {
                  for (var doc in joinedSnapshot.data!.docs) {
                    final data = doc.data() as Map<String, dynamic>;
                    joinedEventIds.add(data["eventId"] ?? "");
                  }
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final doc = events[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final joined = joinedEventIds.contains(doc.id);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Icon(
                          Icons.event,
                          color: joined ? Colors.green : null,
                        ),
                        title: Text(
                          data["title"] ?? "",
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          "${data["venue"] ?? ""}\n${data["date"] ?? ""}",
                        ),
                        isThreeLine: true,
                        trailing: joined
                            ? OutlinedButton.icon(
                          icon: const Icon(Icons.check, size: 16),
                          label: const Text("Joined"),
                          onPressed: null,
                        )
                            : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => joinEvent(
                            doc.id,
                            data["title"] ?? "",
                            data["date"] ?? "",
                          ),
                          child: const Text("Join"),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}