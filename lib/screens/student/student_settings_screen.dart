import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/rainbow_background.dart';
import '../../config/theme_controller.dart';
import '../../widgets/student_drawer.dart';
import '../auth/login_screen.dart';

class StudentSettingsScreen extends StatefulWidget {
  const StudentSettingsScreen({super.key});

  @override
  State<StudentSettingsScreen> createState() => _StudentSettingsScreenState();
}

class _StudentSettingsScreenState extends State<StudentSettingsScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  bool notification = true;
  bool darkMode = ThemeController.isDarkMode.value;

  bool loading = true;

  String fullName = "CampusBloom Student";
  String? photoBase64;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedNotif = prefs.getBool("notification") ?? true;

    final doc = await firestore.collection("users").doc(auth.currentUser!.uid).get();
    final data = doc.data();

    if (!mounted) return;

    setState(() {
      notification = savedNotif;
      fullName = data?["fullName"] ?? "CampusBloom Student";
      photoBase64 = data?["photoBase64"];
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const StudentDrawer(),
      appBar: AppBar(
        title: const Text("Settings"),
        centerTitle: true,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RainbowBackground(
        child: ListView(
          children: [
            const SizedBox(height: 20),
            Center(
              child: CircleAvatar(
                radius: 55,
                backgroundColor: Colors.white,
                backgroundImage: photoBase64 != null
                    ? MemoryImage(base64Decode(photoBase64!))
                    : const AssetImage("assets/logos/logo1.jpg") as ImageProvider,
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                fullName,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 4),
            const Center(
              child: Text(
                "STUDENT",
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1,
                  color: Colors.black54,
                ),
              ),
            ),
            const SizedBox(height: 30),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications),
                    title: const Text("Notifications"),
                    trailing: Switch(
                      value: notification,
                      onChanged: (value) async {
                        setState(() => notification = value);
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool("notification", value);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.dark_mode),
                    title: const Text("Dark Mode"),
                    trailing: Switch(
                      value: darkMode,
                      onChanged: (value) {
                        ThemeController.toggle(value);
                        setState(() => darkMode = value);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.lock),
                    title: const Text("Change Password"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      final user = auth.currentUser;
                      if (user != null && user.email != null) {
                        auth.sendPasswordResetEmail(email: user.email!);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Password reset email sent.")),
                        );
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text("Logout", style: TextStyle(color: Colors.red)),
                    onTap: () async {
                      await auth.signOut();
                      if (!context.mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                            (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}