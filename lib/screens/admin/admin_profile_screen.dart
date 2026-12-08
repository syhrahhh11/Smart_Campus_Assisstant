import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../widgets/admin_drawer.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() =>
      _AdminProfileScreenState();
}

class _AdminProfileScreenState
    extends State<AdminProfileScreen> {

  final FirebaseAuth auth =
      FirebaseAuth.instance;

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final fullNameController =
  TextEditingController();

  final phoneController =
  TextEditingController();

  String email = "";
  String role = "Administrator";

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {

    final uid = auth.currentUser!.uid;

    final doc = await firestore
        .collection("users")
        .doc(uid)
        .get();

    if(doc.exists){

      final data = doc.data()!;

      fullNameController.text =
          data["fullName"] ?? "";

      phoneController.text =
          data["phone"] ?? "";

      email =
          data["email"] ??
              auth.currentUser!.email ??
              "";

      role =
          data["role"] ??
              "Administrator";

    }

    if(mounted){

      setState(() {

        loading = false;

      });

    }

  }

  Future<void> saveProfile() async {

    final uid = auth.currentUser!.uid;

    await firestore
        .collection("users")
        .doc(uid)
        .update({

      "fullName":
      fullNameController.text.trim(),

      "phone":
      phoneController.text.trim(),

    });

    if(!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(

        content: Text(
          "Profile updated successfully.",
        ),

        backgroundColor: Colors.green,

      ),

    );

  }

  @override
  Widget build(BuildContext context) {

    if(loading){

      return const Scaffold(

        body: Center(

          child: CircularProgressIndicator(),

        ),

      );

    }

    return Scaffold(

      drawer: const AdminDrawer(),

      appBar: AppBar(

        backgroundColor: Colors.black,

        foregroundColor: Colors.white,

        title: const Text(
          "Admin Profile",
        ),

        leading: Builder(

          builder: (context){

            return IconButton(

              icon: const Icon(Icons.menu),

              onPressed: (){

                Scaffold.of(context).openDrawer();

              },

            );

          },

        ),

      ),

      body: Container(

        width: double.infinity,

        height: double.infinity,

        decoration: const BoxDecoration(

          gradient: AppColors.rainbowGradient,

        ),

        child: SingleChildScrollView(

          padding: const EdgeInsets.all(20),

          child: Column(

            children: [

              const SizedBox(height:20),

              const CircleAvatar(

                radius:55,

                backgroundColor: Colors.white,

                backgroundImage: AssetImage("assets/logos/admin.png"),

              ),

              const SizedBox(height:15),

              Text(

                fullNameController.text,

                style: const TextStyle(

                  fontSize:24,

                  fontWeight: FontWeight.bold,

                ),

              ),

              Text(

                role.toUpperCase(),

                style: const TextStyle(

                  color: Colors.black54,

                ),

              ),

              const SizedBox(height:30),

              Card(

                elevation:6,

                shape: RoundedRectangleBorder(

                  borderRadius:
                  BorderRadius.circular(20),

                ),

                child: Padding(

                  padding:
                  const EdgeInsets.all(20),

                  child: Column(

                    children: [

                      TextField(

                        controller:
                        fullNameController,

                        decoration:
                        const InputDecoration(

                          labelText:
                          "Full Name",

                          prefixIcon:
                          Icon(Icons.person),

                        ),

                      ),

                      const SizedBox(height:20),

                      TextField(

                        enabled:false,

                        decoration:
                        InputDecoration(

                          labelText:"Email",

                          prefixIcon:
                          const Icon(Icons.email),

                          hintText:email,

                        ),

                      ),

                      const SizedBox(height:20),

                      TextField(

                        controller:
                        phoneController,

                        keyboardType:
                        TextInputType.phone,

                        decoration:
                        const InputDecoration(

                          labelText:
                          "Phone Number",

                          prefixIcon:
                          Icon(Icons.phone),

                        ),

                      ),

                    ],

                  ),

                ),

              ),

              const SizedBox(height:30),

              SizedBox(

                width:double.infinity,

                height:55,

                child: ElevatedButton.icon(

                  style:
                  ElevatedButton.styleFrom(

                    backgroundColor:
                    Colors.black,

                    foregroundColor:
                    Colors.white,

                    shape:
                    RoundedRectangleBorder(

                      borderRadius:
                      BorderRadius.circular(15),

                    ),

                  ),

                  onPressed: saveProfile,

                  icon: const Icon(Icons.save),

                  label: const Text(

                    "Save Changes",

                  ),

                ),

              )

            ],

          ),

        ),

      ),

    );

  }

}