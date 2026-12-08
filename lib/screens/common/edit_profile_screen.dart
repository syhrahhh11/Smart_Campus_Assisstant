import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../common/gradient_scaffold.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return GradientScaffold(
      title: "Profile",
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection("users").doc(uid).get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 10),
              const CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 55, color: Colors.deepPurple),
              ),
              const SizedBox(height: 25),
              _infoTile("Name", data["fullName"]),
              if (data["matricNo"] != null) _infoTile("Matric No", data["matricNo"]),
              if (data["programme"] != null) _infoTile("Programme", data["programme"]),
              if (data["faculty"] != null) _infoTile("Faculty", data["faculty"]),
              if (data["year"] != null) _infoTile("Year", data["year"]),
              if (data["semester"] != null) _infoTile("Semester", data["semester"]),
              if (data["class"] != null) _infoTile("Class", data["class"]),
              _infoTile("Email", data["email"]),
              if (data["phone"] != null) _infoTile("Phone", data["phone"]),
              _infoTile("Role", (data["role"] ?? "").toString().toUpperCase()),
            ],
          );
        },
      ),
    );
  }

  Widget _infoTile(String label, dynamic value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            "${value ?? '-'}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}