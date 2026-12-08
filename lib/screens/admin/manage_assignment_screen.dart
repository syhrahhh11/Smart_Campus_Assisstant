import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../widgets/admin_drawer.dart';
import 'add_edit_assignment_screen.dart';

class ManageAssignmentScreen extends StatefulWidget {
  const ManageAssignmentScreen({super.key});

  @override
  State<ManageAssignmentScreen> createState() =>
      _ManageAssignmentScreenState();
}

class _ManageAssignmentScreenState
    extends State<ManageAssignmentScreen> {

  final searchController = TextEditingController();

  String search = "";

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      drawer: const AdminDrawer(),

        appBar: AppBar(

          title: const Text("Manage Assignment"),

          centerTitle: true,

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
                const AddEditAssignmentScreen(),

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

          padding: const EdgeInsets.all(15),

          child: TextField(

            controller: searchController,

            decoration: InputDecoration(

              hintText:
              "Search Assignment",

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
                    .collection("assignments")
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
                        "No Assignment",
                      ),
                    );

                  }

                  final assignments =
                  snapshot.data!.docs.where((doc){

                    final data =
                    doc.data()
                    as Map<String,dynamic>;

                    final title =
                    (data["title"]??"")
                        .toString()
                        .toLowerCase();

                    return title.contains(search);

                  }).toList();

                  if (assignments.isEmpty) {
                    return const Center(
                      child: Text(
                        "No matching assignment found.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: assignments.length,
                    itemBuilder: (context, index) {

                      final doc = assignments[index];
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
                                data["title"] ?? "",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),

                              const SizedBox(height: 15),

                              assignmentRow(
                                Icons.book,
                                "Subject",
                                data["subject"] ?? "-",
                              ),

                              assignmentRow(
                                Icons.groups,
                                "Class",
                                data["class"] ?? "-",
                              ),

                              assignmentRow(
                                Icons.calendar_today,
                                "Due Date",
                                data["dueDate"] ?? "-",
                              ),

                              assignmentRow(
                                Icons.description,
                                "Description",
                                data["description"] ?? "-",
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
                                            builder: (_) => AddEditAssignmentScreen(
                                              assignmentId: doc.id,
                                              assignmentData: data,
                                            ),
                                          ),
                                        );

                                      },
                                    ),

                                  ),

                                  const SizedBox(width: 10),

                                  Expanded(
                                    child: ElevatedButton.icon(
                                      style:
                                      ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: const Icon(Icons.delete),
                                      label: const Text("Delete"),
                                      onPressed: () {
                                        deleteAssignment(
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

  Widget assignmentRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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

  Future<void> deleteAssignment(
      BuildContext context,
      String assignmentId,
      ) async {

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Assignment"),
        content: const Text(
          "Are you sure you want to delete this assignment?",
        ),
        actions: [

          TextButton(
            onPressed: (){
              Navigator.pop(context,false);
            },
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: (){
              Navigator.pop(context,true);
            },
            child: const Text("Delete"),
          ),

        ],
      ),
    );

    if(confirm==true){

      await FirebaseFirestore.instance
          .collection("assignments")
          .doc(assignmentId)
          .delete();

      if(mounted){

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Assignment deleted successfully",
            ),
          ),
        );

      }

    }

  }

}