import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../widgets/admin_drawer.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  String adminName = "Administrator";

  @override
  void initState() {
    super.initState();
    loadAdminName();
  }

  Future<void> loadAdminName() async {
    final doc = await firestore.collection("users").doc(auth.currentUser!.uid).get();
    if (!mounted) return;
    setState(() {
      adminName = doc.data()?["fullName"] ?? "Administrator";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AdminDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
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
        title: Text(
          "Welcome, $adminName",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.rainbowGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Quick Overview",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: firestore
                            .collection("users")
                            .where("role", isEqualTo: "student")
                            .snapshots(),
                        builder: (context, snapshot) {
                          final count = snapshot.data?.docs.length ?? 0;
                          return dashboardCard(
                            title: "Students",
                            value: count.toString(),
                            icon: Icons.people,
                            color: Colors.blue,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: firestore.collection("classes").snapshots(),
                        builder: (context, snapshot) {
                          final count = snapshot.data?.docs.length ?? 0;
                          return dashboardCard(
                            title: "Classes",
                            value: count.toString(),
                            icon: Icons.school,
                            color: Colors.teal,
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: firestore.collection("assignments").snapshots(),
                        builder: (context, snapshot) {
                          final count = snapshot.data?.docs.length ?? 0;
                          return dashboardCard(
                            title: "Assignments",
                            value: count.toString(),
                            icon: Icons.assignment,
                            color: Colors.orange,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: firestore.collection("attendance").snapshots(),
                        builder: (context, snapshot) {
                          final count = snapshot.data?.docs.length ?? 0;
                          return dashboardCard(
                            title: "Attendance",
                            value: count.toString(),
                            icon: Icons.qr_code_scanner,
                            color: Colors.deepPurple,
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                StreamBuilder<QuerySnapshot>(
                  stream: firestore.collection("buses").snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return infoCard(
                        title: "🚌 Live Bus Tracker",
                        children: [
                          infoTile(Icons.directions_bus, "Status", "No buses added yet"),
                        ],
                      );
                    }

                    final buses = snapshot.data!.docs;

                    return infoCard(
                      title: "🚌 Live Bus Tracker",
                      children: buses.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return infoTile(
                          Icons.directions_bus,
                          data["bus"] ?? "-",
                          "${data["route"] ?? "-"} • ${data["status"] ?? "-"}",
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 18),

                StreamBuilder<QuerySnapshot>(
                  stream: firestore
                      .collection("announcements")
                      .orderBy("createdAt", descending: true)
                      .limit(1)
                      .snapshots(),
                  builder: (context, snapshot) {
                    String latest = "No Announcement";

                    if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                      latest = snapshot.data!.docs.first["title"] ?? "Announcement";
                    }

                    return infoCard(
                      title: "📢 Latest Announcement",
                      children: [
                        infoTile(Icons.campaign, "Announcement", latest),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 18),

                StreamBuilder<QuerySnapshot>(
                  stream: firestore.collection("classes").snapshots(),
                  builder: (context, snapshot) {
                    String active = "No Active Class";

                    if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                      active = snapshot.data!.docs.first["className"] ?? "Today's Class";
                    }

                    return infoCard(
                      title: "📅 Today's Classes",
                      children: [
                        infoTile(Icons.class_, "Current", active),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 18),

                StreamBuilder<QuerySnapshot>(
                  stream: firestore.collection("attendance").snapshots(),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.docs.length ?? 0;

                    return infoCard(
                      title: "📷 Attendance",
                      children: [
                        infoTile(Icons.bar_chart, "Attendance Records", count.toString()),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget dashboardCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color,
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }

  Widget infoCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget infoTile(IconData icon, String title, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}