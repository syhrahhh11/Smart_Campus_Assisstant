import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:convert';

import '../config/app_colors.dart';
import 'app_drawer_tile.dart';
import '../screens/student/student_dashboard.dart';
import '../screens/student/timetable_screen.dart';
import '../screens/student/assignment_screen.dart';
import '../screens/student/attendance_screen.dart';
import '../screens/student/bus_tracker_screen.dart';
import '../screens/student/announcement_screen.dart';
import '../screens/student/event_screen.dart';
import '../screens/student/profile_screen.dart';
import '../screens/student/student_settings_screen.dart';
import '../screens/auth/login_screen.dart';

class StudentDrawer extends StatelessWidget {
  const StudentDrawer({super.key});

  @override
  Widget build(BuildContext context) {

    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Drawer(
      backgroundColor: AppColors.cream,
      width: 280,
      child: SafeArea(
        child: Column(
          children: [

            FutureBuilder<DocumentSnapshot>(
              future: uid == null
                  ? null
                  : FirebaseFirestore.instance
                  .collection("users")
                  .doc(uid)
                  .get(),
              builder: (context, snapshot) {

                String name = "Student";
                String role = "student";
                String? photoBase64;

                if (snapshot.hasData && snapshot.data!.exists) {
                  final data =
                  snapshot.data!.data() as Map<String, dynamic>;
                  name = data["fullName"] ?? "Student";
                  role = data["role"] ?? "student";
                  photoBase64 = data["photoBase64"];
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [

                      CircleAvatar(
                        radius: 34,
                        backgroundColor: Colors.white,
                        backgroundImage: photoBase64 != null
                            ? MemoryImage(base64Decode(photoBase64))
                            : const AssetImage("assets/logos/logo1.jpg")
                        as ImageProvider,
                      ),

                      const SizedBox(height: 12),

                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          role.toUpperCase(),
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                    ],
                  ),
                );

              },
            ),

            const Divider(color: Colors.black12, height: 1),

            const SizedBox(height: 8),

            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [

                  AppDrawerTile(
                    icon: Icons.home,
                    title: "Home",
                    onTap: () => _go(context, const StudentDashboard()),
                  ),

                  AppDrawerTile(
                    icon: Icons.schedule,
                    title: "Timetable",
                    onTap: () => _go(context, const TimetableScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.assignment,
                    title: "Assignments",
                    onTap: () => _go(context, const AssignmentScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.qr_code_scanner,
                    title: "Attendance",
                    onTap: () => _go(context, const AttendanceScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.directions_bus,
                    title: "Bus Tracker",
                    onTap: () => _go(context, const BusTrackerScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.campaign,
                    title: "Announcements",
                    onTap: () => _go(context, const AnnouncementScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.event,
                    title: "Events",
                    onTap: () => _go(context, const EventScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.person,
                    title: "Profile",
                    onTap: () => _go(context, const ProfileScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.settings,
                    title: "Settings",
                    onTap: () => _go(context, const StudentSettingsScreen()),
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.black12, height: 1),

            AppDrawerTile(
              icon: Icons.logout,
              title: "Logout",
              iconColor: Colors.red,
              textColor: Colors.red,
              onTap: () async {

                await FirebaseAuth.instance.signOut();

                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(),
                  ),
                      (_) => false,
                );

              },
            ),

            const SizedBox(height: 12),

          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }
}