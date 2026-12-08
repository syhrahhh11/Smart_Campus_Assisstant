import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../config/rainbow_background.dart';
import '../../widgets/student_drawer.dart';

class AssignmentScreen extends StatefulWidget {
  const AssignmentScreen({super.key});

  @override
  State<AssignmentScreen> createState() =>
      _AssignmentScreenState();
}

class _AssignmentScreenState
    extends State<AssignmentScreen> {

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth auth =
      FirebaseAuth.instance;

  String? studentClass;
  bool loadingClass = true;

  @override
  void initState() {
    super.initState();
    loadStudentClass();
  }

  Future<void> loadStudentClass() async {

    final doc = await firestore
        .collection("users")
        .doc(auth.currentUser!.uid)
        .get();

    if (mounted) {
      setState(() {
        studentClass = doc.data()?["class"];
        loadingClass = false;
      });
    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      drawer: const StudentDrawer(),

      appBar: AppBar(

        backgroundColor: Colors.black,

        foregroundColor: Colors.white,

        title: const Text(
          "Assignment Reminder",
        ),

        centerTitle: true,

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

      body: RainbowBackground(

        child: loadingClass
            ? const Center(child: CircularProgressIndicator())
            : StreamBuilder<QuerySnapshot>(

          stream: firestore
              .collection("assignments")
              .where("class", isEqualTo: studentClass)
              .orderBy("dueDate")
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

                        "No Assignment Available",

                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight:
                          FontWeight.bold,
                        ),

                      ),

                    );

                  }

                  final assignments =
                      snapshot.data!.docs;

                  return ListView.builder(

                      padding:
                      const EdgeInsets.all(15),

                      itemCount:
                      assignments.length,

                      itemBuilder:
                          (context, index) {

                        final assignment =
                        assignments[index];

                        final data =
                        assignment.data()
                        as Map<String, dynamic>;

                        final due =
                        DateTime.parse(
                            data["dueDate"]);

                        return FutureBuilder<DocumentSnapshot>(

                            future: firestore

                                .collection(
                                "assignment_progress")

                                .doc(
                                "${auth.currentUser!.uid}_${assignment.id}")

                                .get(),

                            builder:
                                (context, progressSnap) {

                              bool completed = false;

                              if (progressSnap.hasData &&
                                  progressSnap.data!.exists) {

                                completed =
                                    progressSnap.data!["completed"]
                                        ?? false;

                              }

                              return Card(

                                  elevation: 5,

                                  margin:
                                  const EdgeInsets.only(
                                      bottom: 15),

                                  shape:
                                  RoundedRectangleBorder(

                                    borderRadius:
                                    BorderRadius.circular(
                                        20),

                                  ),

                                  child: ListTile(

                                    contentPadding:
                                    const EdgeInsets.all(
                                        15),

                                    leading: CircleAvatar(

                                      backgroundColor:

                                      completed

                                          ? Colors.green

                                          : Colors.orange,

                                      child: Icon(

                                        completed

                                            ? Icons.check

                                            : Icons.assignment,

                                        color:
                                        Colors.white,

                                      ),

                                    ),

                                    title: Text(

                                      data["title"],

                                      style: TextStyle(

                                        fontWeight:
                                        FontWeight.bold,

                                        decoration:

                                        completed

                                            ? TextDecoration
                                            .lineThrough

                                            : TextDecoration
                                            .none,

                                      ),

                                    ),

                                    subtitle: Column(

                                      crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                      children: [

                                        const SizedBox(
                                            height: 5),

                                        Text(
                                          data["subject"],
                                        ),

                                        Text(
                                          "Class : ${data["class"]}",
                                        ),

                                        Text(
                                          "Due : ${due.day}/${due.month}/${due.year}",
                                        ),

                                        const SizedBox(
                                            height: 8),

                                        Text(

                                          completed
                                              ? "Completed"
                                              : "Pending",

                                          style:
                                          TextStyle(

                                            color:
                                            completed

                                                ? Colors.green

                                                : Colors.orange,

                                            fontWeight:
                                            FontWeight.bold,

                                          ),

                                        ),

                                      ],
                                    ),
                                    trailing: Checkbox(

                                      value: completed,

                                      activeColor: Colors.green,

                                      onChanged: (value) async {

                                        await firestore

                                            .collection(
                                            "assignment_progress")

                                            .doc(
                                            "${auth.currentUser!.uid}_${assignment.id}")

                                            .set({

                                          "studentId":
                                          auth.currentUser!.uid,

                                          "assignmentId":
                                          assignment.id,

                                          "completed":
                                          value ?? false,

                                          "completedAt":
                                          FieldValue.serverTimestamp(),

                                        });

                                        if (mounted) {
                                          setState(() {});
                                        }

                                      },

                                    ),

                                  ),

                              );

                                },

                        );

                          },

                  );

                },

            ),

        ),

    );

  }

}