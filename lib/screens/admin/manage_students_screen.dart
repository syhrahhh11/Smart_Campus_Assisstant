import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../widgets/admin_drawer.dart';
import 'add_edit_student_screen.dart';

class ManageStudentsScreen extends StatefulWidget {
  const ManageStudentsScreen({super.key});

  @override
  State<ManageStudentsScreen> createState() =>
      _ManageStudentsScreenState();
}

class _ManageStudentsScreenState
    extends State<ManageStudentsScreen> {

  final TextEditingController searchController =
  TextEditingController();

  String search = "";

  @override
  Widget build(BuildContext context) {

    return Scaffold(

        backgroundColor: Colors.grey.shade100,

        drawer: const AdminDrawer(),

        appBar: AppBar(

          backgroundColor: Colors.black,

          foregroundColor: Colors.white,

          centerTitle: true,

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

          title: const Text(

            "Manage Students",

            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),

          ),

        ),

        floatingActionButton: FloatingActionButton.extended(

          backgroundColor: Colors.green,

          icon: const Icon(Icons.person_add),

          label: const Text("Add Student"),

          onPressed: () {

            Navigator.push(

              context,

              MaterialPageRoute(

                builder: (_) =>
                const AddEditStudentScreen(),

              ),

            );

          },

        ),

        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.rainbowGradient,
          ),
          child: Column(
            children: [

          Container(

          color: Colors.black,

          padding: const EdgeInsets.fromLTRB(
              15,
              0,
              15,
              20),

          child: TextField(

            controller: searchController,

            decoration: InputDecoration(

              hintText:
              "Search by Name / Matric / Email",

              prefixIcon:
              const Icon(Icons.search),

              filled: true,

              fillColor: Colors.white,

              border: OutlineInputBorder(

                borderRadius:
                BorderRadius.circular(15),

                borderSide: BorderSide.none,

              ),

            ),

            onChanged: (value) {

              setState(() {

                search =
                    value.toLowerCase();

              });

            },

          ),

        ),

        Expanded(

            child: StreamBuilder<QuerySnapshot>(

                stream: FirebaseFirestore.instance
                    .collection("users")
                    .where("role",
                    isEqualTo: "student")
                    .snapshots(),

                builder: (context, snapshot) {

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {

                    return const Center(

                      child:
                      CircularProgressIndicator(),

                    );

                  }

                  if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {

                    return const Center(

                      child: Text(

                        "No Students Found",

                        style: TextStyle(
                          fontSize: 18,
                        ),

                      ),

                    );

                  }

                  final students = snapshot.data!.docs
                      .where((student) {

                    final data = student.data()
                    as Map<String, dynamic>;

                    final fullName =
                    (data["fullName"] ?? "")
                        .toString()
                        .toLowerCase();

                    final matric =
                    (data["matricNo"] ?? "")
                        .toString()
                        .toLowerCase();

                    final email =
                    (data["email"] ?? "")
                        .toString()
                        .toLowerCase();

                    return fullName
                        .contains(search) ||

                        matric
                            .contains(search) ||

                        email
                            .contains(search);

                  }).toList();

                  if (students.isEmpty) {
                    return const Center(
                      child: Text(
                        "No matching student found.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      final data =
                      student.data() as Map<String, dynamic>;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(18),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [

                              Row(
                                children: [

                                  const CircleAvatar(
                                    radius: 28,
                                    child: Icon(Icons.person),
                                  ),

                                  const SizedBox(width: 15),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [

                                        Text(
                                          data["fullName"] ?? "",
                                          style: const TextStyle(
                                            fontWeight:
                                            FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),

                                        Text(
                                          data["matricNo"] ?? "",
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                          ),
                                        ),

                                      ],
                                    ),
                                  ),

                                ],
                              ),

                              const SizedBox(height: 15),

                              infoRow(
                                Icons.school,
                                "Faculty",
                                data["faculty"] ?? "-",
                              ),

                              infoRow(
                                Icons.computer,
                                "Programme",
                                data["programme"] ?? "-",
                              ),

                              infoRow(
                                Icons.groups,
                                "Class",
                                data["class"] ?? "-",
                              ),

                              infoRow(
                                Icons.phone,
                                "Phone",
                                data["phone"] ?? "-",
                              ),

                              infoRow(
                                Icons.email,
                                "Email",
                                data["email"] ?? "-",
                              ),

                              const Divider(height: 30),

                              Row(
                                children: [

                                  Expanded(
                                    child: OutlinedButton.icon(
                                      icon:
                                      const Icon(Icons.edit),
                                      label:
                                      const Text("Edit"),
                                      onPressed: () {

                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AddEditStudentScreen(
                                                  studentId:
                                                  student.id,
                                                  studentData:
                                                  data,
                                                ),
                                          ),
                                        );

                                      },
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  Expanded(
                                    child: ElevatedButton.icon(
                                      icon:
                                      const Icon(Icons.delete),
                                      label:
                                      const Text("Delete"),
                                      style:
                                      ElevatedButton.styleFrom(
                                        backgroundColor:
                                        Colors.red,
                                        foregroundColor:
                                        Colors.white,
                                      ),
                                      onPressed: () {
                                        deleteStudent(
                                          context,
                                          student.id,
                                        );
                                      },
                                    ),
                                  ),

                                ],
                              ),

                            ],
                          ),
                        ),
                      );
                    },
                  );

                },
            ),
        ),
            ],
          ),
        ),
    );
  }

  Widget infoRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primaryColor,
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            "$title : ",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Future<void> deleteStudent(
      BuildContext context,
      String studentId,
      ) async {
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Student"),
          content: const Text(
            "Are you sure you want to delete this student?",
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () {
                Navigator.pop(context, false);
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text("Delete"),
              onPressed: () {
                Navigator.pop(context, true);
              },
            ),
          ],
        );
      },
    );

    if (delete == true) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(studentId)
          .delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Student deleted successfully"),
          ),
        );
      }
    }
  }
}