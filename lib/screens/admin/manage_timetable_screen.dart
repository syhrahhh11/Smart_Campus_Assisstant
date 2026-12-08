import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../widgets/admin_drawer.dart';
import 'add_edit_timetable_screen.dart';

class ManageTimetableScreen extends StatefulWidget {
  const ManageTimetableScreen({super.key});

  @override
  State<ManageTimetableScreen> createState() =>
      _ManageTimetableScreenState();
}

class _ManageTimetableScreenState
    extends State<ManageTimetableScreen> {

  final searchController = TextEditingController();

  String search = "";

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      drawer: const AdminDrawer(),

        appBar: AppBar(

          backgroundColor: Colors.black,

          foregroundColor: Colors.white,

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

          title: const Text(
            "Manage Timetable",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

        ),

        floatingActionButton:
        FloatingActionButton.extended(

          backgroundColor: Colors.green,

          icon: const Icon(Icons.add),

          label: const Text("Add New"),

          onPressed: () {

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                const AddEditTimetableScreen(),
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

          padding:
          const EdgeInsets.fromLTRB(
              15,
              0,
              15,
              20),

          child: TextField(

            controller: searchController,

            decoration: InputDecoration(

              hintText:
              "Search Subject / Class",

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

            onChanged: (value){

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
                    .collection("timetable")
                    .snapshots(),

                builder: (context,snapshot){

                  if(snapshot.connectionState==
                      ConnectionState.waiting){

                    return const Center(

                      child:
                      CircularProgressIndicator(),

                    );

                  }

                  if(!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty){

                    return const Center(

                      child: Text(

                        "No Timetable",

                        style: TextStyle(
                          fontSize:18,
                        ),

                      ),

                    );

                  }

                  final timetable =
                  snapshot.data!.docs.where((doc){

                    final data =
                    doc.data()
                    as Map<String,dynamic>;

                    final subject =
                    (data["subject"]??"")
                        .toString()
                        .toLowerCase();

                    final studentClass =
                    (data["class"]??"")
                        .toString()
                        .toLowerCase();

                    return subject.contains(search)
                        ||
                        studentClass.contains(search);

                  }).toList();

                  if (timetable.isEmpty) {
                    return const Center(
                      child: Text(
                        "No timetable found.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: timetable.length,
                    itemBuilder: (context, index) {

                      final doc = timetable[index];

                      final data =
                      doc.data() as Map<String, dynamic>;

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.only(bottom: 16),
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

                              Text(
                                data["subject"] ?? "",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),

                              const SizedBox(height: 15),

                              timetableRow(
                                Icons.person,
                                "Lecturer",
                                data["lecturer"] ?? "-",
                              ),

                              timetableRow(
                                Icons.location_on,
                                "Venue",
                                data["venue"] ?? "-",
                              ),

                              timetableRow(
                                Icons.calendar_today,
                                "Day",
                                data["day"] ?? "-",
                              ),

                              timetableRow(
                                Icons.access_time,
                                "Start",
                                data["startTime"] ?? "-",
                              ),

                              timetableRow(
                                Icons.access_time_filled,
                                "End",
                                data["endTime"] ?? "-",
                              ),

                              timetableRow(
                                Icons.groups,
                                "Class",
                                data["class"] ?? "-",
                              ),

                              const Divider(height: 30),

                              Row(
                                children: [

                                  Expanded(
                                    child: OutlinedButton.icon(
                                      icon: const Icon(Icons.edit),
                                      label: const Text("Edit"),
                                      onPressed: () {

                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => AddEditTimetableScreen(
                                              timetableId: doc.id,
                                              timetableData: data,
                                            ),
                                          ),
                                        );

                                      },
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  Expanded(
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: const Icon(Icons.delete),
                                      label: const Text("Delete"),
                                      onPressed: () {
                                        deleteTimetable(
                                          context,
                                          doc.id,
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

  Widget timetableRow(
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
            color: AppColors.primary,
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

  Future<void> deleteTimetable(
      BuildContext context,
      String timetableId,
      ) async {

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Timetable"),
        content: const Text(
          "Are you sure you want to delete this timetable?",
        ),
        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text("Delete"),
          ),

        ],
      ),
    );

    if (confirm == true) {

      await FirebaseFirestore.instance
          .collection("timetable")
          .doc(timetableId)
          .delete();

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Timetable deleted successfully",
            ),
          ),
        );

      }

    }

  }

}