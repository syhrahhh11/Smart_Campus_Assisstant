import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../config/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/class_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 60,
      maxWidth: 512,
    );

    if (picked == null) return;

    final bytes = await File(picked.path).readAsBytes();

    setState(() {
      photoBase64 = base64Encode(bytes);
    });
  }

  final _formKey = GlobalKey<FormState>();

  final ClassService classService = ClassService();
  final fullNameController = TextEditingController();
  final matricController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final programmeController = TextEditingController();

  String programme = "Bachelor of Software Development";
  String year = "Year 1";
  String semester = "Semester 1";
  String studentClass = "SD2201";

  bool hidePassword = true;
  String? photoBase64;
  bool hideConfirmPassword = true;

  String faculty = "Faculty of Informatics & Computing";

  final List<String> facultyList = [
    "Faculty of Informatics & Computing",
    "Faculty of Medicine",
    "Faculty of Business",
    "Faculty of Agriculture",
    "Faculty of Languages",
  ];

  final List<String> programmeList = [
    "Bachelor of Software Development",
    "Bachelor of Computing Internet",
    "Bachelor of Cyber Security",
    "Bachelor of Informatics Media",
  ];

  final List<String> yearList = [
    "Year 1",
    "Year 2",
    "Year 3",
    "Year 4",
  ];

  final List<String> semesterList = [
    "Semester 1",
    "Semester 2",
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(
          gradient: AppColors.rainbowGradient,
        ),

        child: SafeArea(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(20),

            child: Form(

              key: _formKey,

              child: Column(

                children: [

                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: pickImage,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          backgroundImage: photoBase64 != null
                              ? MemoryImage(base64Decode(photoBase64!))
                              : null,
                          child: photoBase64 == null
                              ? const Icon(
                            Icons.person_add,
                            size: 60,
                            color: Colors.deepPurple,
                          )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.deepPurple,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Create Account",
                    style: TextStyle(
                      fontSize: 30,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 30),

                  Container(

                    padding: const EdgeInsets.all(25),

                    decoration: BoxDecoration(

                      color: Colors.white,

                      borderRadius: BorderRadius.circular(30),

                    ),

                    child: Column(

                      children: [

                      TextFormField(
                      controller: fullNameController,
                      decoration: const InputDecoration(
                        labelText: "Full Name",
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Enter your full name";
                        }
                        return null;
                      },
                    ),

                        const SizedBox(height:20),

                        DropdownButtonFormField<String>(
                          initialValue: programme,
                          decoration: const InputDecoration(
                            labelText: "Programme",
                            prefixIcon: Icon(Icons.computer),
                          ),
                          items: programmeList.map((item) {
                            return DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              programme = value!;
                            });
                          },
                        ),

                        const SizedBox(height: 20),

                        DropdownButtonFormField<String>(
                          initialValue: year,
                          decoration: const InputDecoration(
                            labelText: "Year",
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          items: yearList.map((item) {
                            return DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              year = value!;
                            });
                          },
                        ),

                        const SizedBox(height: 20),

                        DropdownButtonFormField<String>(
                          initialValue: semester,
                          decoration: const InputDecoration(
                            labelText: "Semester",
                            prefixIcon: Icon(Icons.event_note),
                          ),
                          items: semesterList.map((item) {
                            return DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              semester = value!;
                            });
                          },
                        ),

                        const SizedBox(height: 20),

                        StreamBuilder<QuerySnapshot>(
                          stream: classService.getClasses(),
                          builder: (context, snapshot) {

                            if (!snapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            final docs = snapshot.data!.docs;

                            final classList = docs
                                .map((e) => e["className"].toString())
                                .toList();

                            if (classList.isNotEmpty &&
                                !classList.contains(studentClass)) {
                              studentClass = classList.first;
                            }

                            return DropdownButtonFormField<String>(
                              initialValue:
                              classList.isEmpty ? null : studentClass,
                              decoration: const InputDecoration(
                                labelText: "Class",
                                prefixIcon: Icon(Icons.groups),
                              ),
                              items: classList.map((item) {
                                return DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  studentClass = value!;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please select a class";
                                }
                                return null;
                              },
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        TextFormField(

                          controller: matricController,

                          decoration: const InputDecoration(

                            labelText: "Matric Number",

                            prefixIcon: Icon(Icons.badge),

                          ),

                        ),

                        const SizedBox(height:20),

                        DropdownButtonFormField(

                          initialValue: faculty,

                          decoration: const InputDecoration(

                            labelText: "Faculty",

                            prefixIcon: Icon(Icons.school),

                          ),

                          items: facultyList.map((e){

                            return DropdownMenuItem(

                              value: e,

                              child: Text(e),

                            );

                          }).toList(),

                          onChanged: (value){

                            setState(() {

                              faculty=value!;

                            });

                          },

                        ),

                        const SizedBox(height:20),

                        TextFormField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: "Phone Number",
                            prefixIcon: Icon(Icons.phone),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Enter phone number";
                            }

                            if (value.length < 10) {
                              return "Invalid phone number";
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height:20),

                        TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: "Email",
                            prefixIcon: Icon(Icons.email),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Enter your email";
                            }

                            if (!value.contains("@")) {
                              return "Enter a valid email";
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height:20),

                        TextFormField(

                          controller: passwordController,

                          obscureText: hidePassword,

                          decoration: InputDecoration(

                            labelText: "Password",

                            prefixIcon: const Icon(Icons.lock),

                            suffixIcon: IconButton(

                              icon: Icon(

                                hidePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,

                              ),

                              onPressed: (){

                                setState(() {

                                  hidePassword=!hidePassword;

                                });

                              },

                            ),

                          ),

                        ),

                        const SizedBox(height:20),

                        TextFormField(
                          controller: confirmPasswordController,
                          obscureText: hideConfirmPassword,
                          decoration: InputDecoration(
                            labelText: "Confirm Password",
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                hideConfirmPassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  hideConfirmPassword = !hideConfirmPassword;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Confirm your password";
                            }

                            if (value != passwordController.text) {
                              return "Passwords do not match";
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height:30),

                        SizedBox(

                          width: double.infinity,

                          height:55,

                          child: ElevatedButton(

                            onPressed: () async {

                              if (_formKey.currentState!.validate()) {

                                final auth = AuthService();

                                String? result = await auth.register(
                                  fullName: fullNameController.text.trim(),
                                  matricNo: matricController.text.trim(),
                                  faculty: faculty,
                                  programme: programme,
                                  year: year,
                                  semester: semester,
                                  studentClass: studentClass,
                                  phone: phoneController.text.trim(),
                                  email: emailController.text.trim(),
                                  password: passwordController.text,
                                  photoBase64: photoBase64,
                                );

                                if (result == null) {

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Registration Successful"),
                                    ),
                                  );

                                  Navigator.pop(context);

                                } else {

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(result)),
                                  );

                                }

                              }

                            },

                            child: const Text(

                              "CREATE ACCOUNT",

                              style: TextStyle(
                                fontSize:18,
                                fontWeight: FontWeight.bold,
                              ),

                            ),

                          ),

                        ),

                        const SizedBox(height:15),

                        TextButton(

                          onPressed: (){

                            Navigator.pop(context);

                          },

                          child: const Text(

                            "Already have an account? Login",

                          ),

                        )

                      ],

                    ),

                  )

                ],

              ),

            ),

          ),

        ),

      ),

    );

  }

}