import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_colors.dart';
import '../../config/rainbow_background.dart';
import '../../widgets/student_drawer.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  bool loading = true;
  bool uploadingPhoto = false;
  bool saving = false;

  Map<String, dynamic> userData = {};
  String? photoBase64;

  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {

    final user = auth.currentUser;

    if (user == null) return;

    final doc = await firestore.collection("users").doc(user.uid).get();

    if (!mounted) return;

    setState(() {
      userData = doc.data() ?? {};
      photoBase64 = userData["photoBase64"];
      fullNameController.text = userData["fullName"] ?? "";
      phoneController.text = userData["phone"] ?? "";
      loading = false;
    });

  }

  Future<void> pickAndUploadPhoto() async {

    final user = auth.currentUser;

    if (user == null) return;

    final picker = ImagePicker();

    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 500,
      imageQuality: 60,
    );

    if (picked == null) return;

    setState(() {
      uploadingPhoto = true;
    });

    try {

      final bytes = await picked.readAsBytes();

      final encoded = base64Encode(bytes);

      await firestore.collection("users").doc(user.uid).update({
        "photoBase64": encoded,
      });

      if (!mounted) return;

      setState(() {
        photoBase64 = encoded;
        uploadingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile photo updated.")),
      );

    } catch (e) {

      if (!mounted) return;

      setState(() {
        uploadingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update photo: $e")),
      );

    }

  }

  Future<void> _openEditSheet() async {

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                "Edit Profile",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: fullNameController,
                decoration: const InputDecoration(
                  labelText: "Full Name",
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: saving ? null : _saveProfile,
                  child: saving
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text("SAVE CHANGES"),
                ),
              ),

            ],
          ),
        );
      },
    );

  }

  Future<void> _saveProfile() async {

    final user = auth.currentUser;

    if (user == null) return;

    if (fullNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name cannot be empty.")),
      );
      return;
    }

    setState(() {
      saving = true;
    });

    try {

      await firestore.collection("users").doc(user.uid).update({
        "fullName": fullNameController.text.trim(),
        "phone": phoneController.text.trim(),
      });

      if (!mounted) return;

      setState(() {
        userData["fullName"] = fullNameController.text.trim();
        userData["phone"] = phoneController.text.trim();
        saving = false;
      });

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully.")),
      );

    } catch (e) {

      if (!mounted) return;

      setState(() {
        saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update profile: $e")),
      );

    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const StudentDrawer(),
      appBar: AppBar(
        title: const Text("Student Profile"),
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
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RainbowBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [

            Center(
              child: Stack(
                children: [

                  CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.white,
                    backgroundImage: photoBase64 != null
                        ? MemoryImage(base64Decode(photoBase64!))
                        : null,
                    child: photoBase64 == null
                        ? const Icon(Icons.person, size: 60)
                        : null,
                  ),

                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: uploadingPhoto ? null : pickAndUploadPhoto,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.deepPurple,
                        child: uploadingPhoto
                            ? const Padding(
                          padding: EdgeInsets.all(4),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(
                          Icons.camera_alt,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 10),

            Center(
              child: TextButton.icon(
                onPressed: _openEditSheet,
                icon: const Icon(Icons.edit, size: 16),
                label: const Text("Edit Profile"),
              ),
            ),

            const SizedBox(height: 15),

            profileTile("Name", userData["fullName"] ?? "-"),
            profileTile("Matric No", userData["matricNo"] ?? "-"),
            profileTile("Programme", userData["programme"] ?? "-"),
            profileTile("Faculty", userData["faculty"] ?? "-"),
            profileTile("Class", userData["class"] ?? "-"),
            profileTile("Email", userData["email"] ?? "-"),
            profileTile("Phone", userData["phone"] ?? "-"),

            const SizedBox(height: 30),

          ],
        ),
      ),
    );
  }

  static Widget profileTile(String title, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}