import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/class_service.dart';
import '../../config/app_colors.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class AddEditStudentScreen extends StatefulWidget {

  final String? studentId;

  final Map<String, dynamic>? studentData;

  const AddEditStudentScreen({
    super.key,
    this.studentId,
    this.studentData,
  });

  @override
  State<AddEditStudentScreen> createState() =>
      _AddEditStudentScreenState();
}

class _AddEditStudentScreenState
    extends State<AddEditStudentScreen> {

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

  bool loading = false;

  bool hidePassword = true;
  String? photoBase64;

  final FirebaseAuth auth = FirebaseAuth.instance;

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final fullNameController =
  TextEditingController();

  final matricController =
  TextEditingController();

  final phoneController =
  TextEditingController();

  final emailController =
  TextEditingController();

  final passwordController =
  TextEditingController();

  String faculty =
      "Faculty of Informatics & Computing";

  String programme =
      "Bachelor of Software Development";

  String year = "Year 1";

  String semester = "Semester 1";

  String studentClass = "SD2201";

  final ClassService classService = ClassService();

  final facultyList = [

    "Faculty of Informatics & Computing",

    "Faculty of Medicine",

    "Faculty of Business",

    "Faculty of Agriculture",

    "Faculty of Islamic Contemporary Studies",

  ];

  final programmeList = [

    "Bachelor of Software Development",

    "Bachelor of Computer Science",

    "Bachelor of Cyber Security",

  ];

  final yearList = [

    "Year 1",

    "Year 2",

    "Year 3",

    "Year 4",

  ];

  final semesterList = [

    "Semester 1",

    "Semester 2",

  ];

  bool get isEdit =>
      widget.studentId != null;

  @override
  void initState() {

    super.initState();

    if (isEdit) {

      final data = widget.studentData!;

      photoBase64 = data["photoBase64"];

      fullNameController.text =
          data["fullName"] ?? "";

      matricController.text =
          data["matricNo"] ?? "";

      phoneController.text =
          data["phone"] ?? "";

      emailController.text =
          data["email"] ?? "";

      faculty =
          data["faculty"] ??
              faculty;

      programme =
          data["programme"] ??
              programme;

      year =
          data["year"] ??
              year;

      semester =
          data["semester"] ??
              semester;

      studentClass =
          data["class"] ??
              studentClass;

    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

        backgroundColor:
        Colors.grey.shade100,

        appBar: AppBar(

          backgroundColor:
          Colors.black,

          foregroundColor:
          Colors.white,

          elevation: 0,

          centerTitle: true,

          title: Text(

            isEdit

                ? "Edit Student"

                : "Add Student",

          ),

        ),

        body: SafeArea(

          child: Form(

            key: _formKey,

            child: ListView(

              padding:
              const EdgeInsets.all(20),

              children: [

                Center(
                  child: GestureDetector(
                    onTap: pickImage,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 55,
                          backgroundColor: AppColors.primary,
                          backgroundImage: photoBase64 != null
                              ? MemoryImage(base64Decode(photoBase64!))
                              : null,
                          child: photoBase64 == null
                              ? const Icon(
                            Icons.person,
                            size: 55,
                            color: Colors.white,
                          )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.black,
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
                ),

          const SizedBox(height: 30),

            TextFormField(
              controller: fullNameController,
              decoration: const InputDecoration(
                labelText: "Full Name",
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Enter full name";
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: matricController,
              decoration: const InputDecoration(
                labelText: "Matric Number",
                prefixIcon: Icon(Icons.badge),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Enter matric number";
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              initialValue: faculty,
              decoration: const InputDecoration(
                labelText: "Faculty",
                prefixIcon: Icon(Icons.school),
                border: OutlineInputBorder(),
              ),
              items: facultyList.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  faculty = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              initialValue: programme,
              decoration: const InputDecoration(
                labelText: "Programme",
                prefixIcon: Icon(Icons.computer),
                border: OutlineInputBorder(),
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
                border: OutlineInputBorder(),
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
                border: OutlineInputBorder(),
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

                StreamBuilder(
                  stream: classService.getClasses(),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }

                    final docs = snapshot.data!.docs;

                    final classList = docs
                        .map((e) => e["className"].toString())
                        .toList();

                    // Prevent invalid selected value
                    if (!classList.contains(studentClass) &&
                        classList.isNotEmpty) {
                      studentClass = classList.first;
                    }

                    return DropdownButtonFormField<String>(
                      initialValue:
                      classList.isEmpty ? null : studentClass,

                      decoration: const InputDecoration(
                        labelText: "Class",
                        prefixIcon: Icon(Icons.groups),
                        border: OutlineInputBorder(),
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
                    );
                  },
                ),

                const SizedBox(height: 20),

            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Phone Number",
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: "Email",
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Enter email";
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            if (!isEdit)
      TextFormField(
      controller: passwordController,
      obscureText: hidePassword,
      decoration: InputDecoration(
        labelText: "Password",
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.lock),
        suffixIcon: IconButton(
          icon: Icon(
            hidePassword
                ? Icons.visibility
                : Icons.visibility_off,
          ),
          onPressed: () {
            setState(() {
              hidePassword = !hidePassword;
            });
          },
        ),
      ),
      validator: (value) {
        if (!isEdit &&
            (value == null || value.length < 6)) {
          return "Minimum 6 characters";
        }
        return null;
      },
    ),

    const SizedBox(height: 30),

    SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
    backgroundColor: Colors.green,
    foregroundColor: Colors.white,
    ),
    icon: loading
    ? const SizedBox(
    width: 20,
    height: 20,
    child: CircularProgressIndicator(
    color: Colors.white,
    strokeWidth: 2,
    ),
    )
        : Icon(
    isEdit ? Icons.save : Icons.person_add,
    ),
    label: Text(
    loading
    ? "Please Wait..."
        : isEdit
    ? "UPDATE STUDENT"
        : "ADD STUDENT",
    ),
    onPressed: loading
    ? null
        : () async {
    if (!_formKey.currentState!.validate()) {
    return;
    }

    setState(() {
    loading = true;
    });

    try {

      if (isEdit) {

        await firestore
            .collection("users")
            .doc(widget.studentId)
            .update({

          if (photoBase64 != null) "photoBase64": photoBase64,

          "fullName": fullNameController.text.trim(),

    "matricNo": matricController.text.trim(),

    "faculty": faculty,

    "programme": programme,

    "year": year,

    "semester": semester,

    "class": studentClass,

    "phone": phoneController.text.trim(),

    "email": emailController.text.trim(),

    });

    } else {

    DocumentReference doc =
    firestore.collection("users").doc();

    await doc.set({

      "uid": doc.id,

      if (photoBase64 != null) "photoBase64": photoBase64,

      "fullName": fullNameController.text.trim(),

    "matricNo": matricController.text.trim(),

    "faculty": faculty,

    "programme": programme,

    "year": year,

    "semester": semester,

    "class": studentClass,

    "phone": phoneController.text.trim(),

    "email": emailController.text.trim(),

    "role": "student",

    "status": "Pending Registration",

    "createdAt": FieldValue.serverTimestamp(),

    });

    }

    if (mounted) {

    ScaffoldMessenger.of(context)
        .showSnackBar(

    SnackBar(

    content: Text(

    isEdit

    ? "Student updated successfully"

        : "Student added successfully",

    ),

    ),

    );

    Navigator.pop(context);

    }

    } on FirebaseAuthException catch (e) {

    ScaffoldMessenger.of(context).showSnackBar(

    SnackBar(

    content: Text(

    e.message ??
    "Authentication Error",

    ),

    ),

    );

    } catch (e) {

    ScaffoldMessenger.of(context).showSnackBar(

    SnackBar(

    content: Text(

    e.toString(),

    ),

    ),

    );

    }

    if (mounted) {

    setState(() {

    loading = false;

    });

    }

    },
    ),
    ),

    const SizedBox(height: 20),
              ],
            ),
          ),
        ),
    );
  }
}
