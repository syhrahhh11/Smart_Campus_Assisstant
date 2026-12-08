import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../screens/admin/admin_profile_screen.dart';
import 'app_drawer_tile.dart';
import '../screens/admin/admin_dashboard.dart';
import '../screens/admin/manage_students_screen.dart';
import '../screens/admin/manage_classes_screen.dart';
import '../screens/admin/manage_assignment_screen.dart';
import '../screens/admin/manage_events_screen.dart';
import '../screens/admin/manage_timetable_screen.dart';
import '../screens/admin/manage_announcements_screen.dart';
import '../screens/admin/attendance_report_screen.dart';
import '../screens/admin/generate_qr_screen.dart';
import '../screens/admin/admin_settings_screen.dart';
import '../screens/common/about_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/admin/manage_bus_screen.dart';


class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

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

                String name = "Administrator";
                String role = "admin";

                if (snapshot.hasData && snapshot.data!.exists) {
                  final data =
                  snapshot.data!.data() as Map<String, dynamic>;
                  name = data["fullName"] ?? "Administrator";
                  role = data["role"] ?? "admin";
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [

                      CircleAvatar(
                        radius: 34,
                        backgroundColor: Colors.white,
                        backgroundImage: const AssetImage(
                          "assets/logos/admin.png",
                        ),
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
                    icon: Icons.dashboard,
                    title: "Dashboard",
                    onTap: () => _go(context, const AdminDashboard()),
                  ),

                  AppDrawerTile(
                    icon: Icons.people,
                    title: "Students",
                    onTap: () => _go(context, const ManageStudentsScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.school,
                    title: "Classes",
                    onTap: () => _go(context, const ManageClassesScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.assignment,
                    title: "Assignments",
                    onTap: () =>
                        _go(context, const ManageAssignmentScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.schedule,
                    title: "Timetable",
                    onTap: () =>
                        _go(context, const ManageTimetableScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.campaign,
                    title: "Announcements",
                    onTap: () =>
                        _go(context, const ManageAnnouncementsScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.event,
                    title: "Events",
                    onTap: () =>
                        _go(context, const ManageEventsScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.bar_chart,
                    title: "Attendance Report",
                    onTap: () =>
                        _go(context, const AttendanceReportScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.directions_bus,
                    title: "Bus Tracker",
                    onTap: () =>
                        _go(context, const ManageBusScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.qr_code,
                    title: "Generate QR",
                    onTap: () => _go(context, const GenerateQrScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.settings,
                    title: "Settings",
                    onTap: () => _go(context, const AdminSettingsScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.person,
                    title: "Admin Profile",
                    onTap: () =>
                        _go(context, const AdminProfileScreen()),
                  ),

                  AppDrawerTile(
                    icon: Icons.info_outline,
                    title: "About",
                    onTap: () => _go(context, const AboutScreen()),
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