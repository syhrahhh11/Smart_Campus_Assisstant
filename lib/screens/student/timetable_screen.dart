import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../config/rainbow_background.dart';
import '../../widgets/student_drawer.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() =>
      _TimetableScreenState();
}

class _TimetableScreenState
    extends State<TimetableScreen> {

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth auth =
      FirebaseAuth.instance;

  String studentClass = "";

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadStudent();
  }

  Future<void> loadStudent() async {

    final uid = auth.currentUser!.uid;

    final student = await firestore
        .collection("users")
        .doc(uid)
        .get();

    studentClass = student["class"];

    setState(() {
      loading = false;
    });

  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(

      backgroundColor: Colors.transparent,

      drawer: const StudentDrawer(),

      appBar: AppBar(

        title: const Text("My Timetable"),

        centerTitle: true,

        backgroundColor: Colors.transparent,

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

      body: RainbowBackground(

        child: StreamBuilder<QuerySnapshot>(

          stream: firestore
              .collection("timetable")
              .where(
            "class",
            isEqualTo: studentClass,
          )
              .snapshots(),

          builder: (context, snapshot) {

            if (snapshot.connectionState ==
                ConnectionState.waiting) {

              return const Center(
                child: CircularProgressIndicator(),
              );

            }

            if (!snapshot.hasData ||
                snapshot.data!.docs.isEmpty) {

              return const Center(
                child: Text(
                  "No timetable available.",
                ),
              );

            }

            final timetable =
                snapshot.data!.docs;

            return ListView.builder(

              padding: const EdgeInsets.all(16),

              itemCount: timetable.length,

              itemBuilder: (context,index){

                final data =
                timetable[index].data()
                as Map<String,dynamic>;

                return Card(

                  elevation: 5,

                  margin:
                  const EdgeInsets.only(bottom:15),

                  shape: RoundedRectangleBorder(

                    borderRadius:
                    BorderRadius.circular(18),

                  ),

                  child: Padding(

                    padding:
                    const EdgeInsets.all(18),

                    child: Row(

                      children: [

                        Container(

                          width: 90,

                          height: 90,

                          decoration: BoxDecoration(

                            color: AppColors.primary,

                            borderRadius:
                            BorderRadius.circular(18),

                          ),

                          child: Center(

                            child: Text(

                              "${data["startTime"]}\n-\n${data["endTime"]}",

                              textAlign: TextAlign.center,

                              style: const TextStyle(

                                color: Colors.black,

                                fontWeight: FontWeight.bold,

                              ),

                            ),

                          ),

                        ),

                        const SizedBox(width:15),

                        Expanded(

                          child: Column(

                            crossAxisAlignment:
                            CrossAxisAlignment.start,

                            children: [

                              Text(

                                data["subject"],

                                style: const TextStyle(

                                  fontSize:20,

                                  fontWeight: FontWeight.bold,

                                ),

                              ),

                              const SizedBox(height:8),

                              Text(
                                "👨‍🏫 ${data["lecturer"]}",
                              ),

                              Text(
                                "📍 ${data["venue"]}",
                              ),

                              Text(
                                "📅 ${data["day"]}",
                              ),

                              Text(
                                "👥 ${data["class"]}",
                              ),

                            ],

                          ),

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

    );

  }

}