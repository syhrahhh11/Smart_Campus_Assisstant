import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../widgets/admin_drawer.dart';
import 'add_edit_class_screen.dart';

class ManageClassesScreen extends StatefulWidget {
  const ManageClassesScreen({super.key});

  @override
  State<ManageClassesScreen> createState() =>
      _ManageClassesScreenState();
}

class _ManageClassesScreenState
    extends State<ManageClassesScreen> {

  final searchController = TextEditingController();

  String search = "";

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.transparent,

        drawer: const AdminDrawer(),

        appBar: AppBar(

          title: const Text("Manage Classes"),

          centerTitle: true,

          foregroundColor: Colors.white,

          backgroundColor: Colors.black,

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

          label: const Text("Add Class"),

          onPressed: () {

            Navigator.push(

              context,

              MaterialPageRoute(

                builder: (_) =>
                const AddEditClassScreen(),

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

              hintText: "Search Class",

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
                    .collection("classes")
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
                        "No Classes",
                      ),

                    );

                  }

                  final classes =
                  snapshot.data!.docs.where((doc){

                    final data =
                    doc.data()
                    as Map<String,dynamic>;

                    final className =
                    (data["className"]??"")
                        .toString()
                        .toLowerCase();

                    return className.contains(search);

                  }).toList();

                  if (classes.isEmpty) {
                    return const Center(
                      child: Text(
                        "No matching class found.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: classes.length,
                    itemBuilder: (context, index) {

                      final doc = classes[index];

                      final data =
                      doc.data() as Map<String, dynamic>;

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.only(bottom: 15),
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
                                data["className"] ?? "",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 15),

                              classRow(
                                Icons.school,
                                "Programme",
                                data["programme"] ?? "-",
                              ),

                              classRow(
                                Icons.calendar_today,
                                "Year",
                                data["year"] ?? "-",
                              ),

                              classRow(
                                Icons.menu_book,
                                "Semester",
                                data["semester"] ?? "-",
                              ),

                              StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection("users")
                                    .where("role", isEqualTo: "student")
                                    .where("classId", isEqualTo: doc.id)
                                    .snapshots(),
                                builder: (context, studentSnapshot) {
                                  final total = studentSnapshot.hasData
                                      ? studentSnapshot.data!.docs.length
                                      : 0;

                                  return classRow(
                                    Icons.people,
                                    "Students",
                                    total.toString(),
                                  );
                                },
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

                                            builder: (_) => AddEditClassScreen(

                                              classId: doc.id,

                                              classData: data,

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
                                      icon:
                                      const Icon(Icons.delete),
                                      label:
                                      const Text("Delete"),
                                      onPressed: () {
                                        deleteClass(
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

  Widget classRow(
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

  Future<void> deleteClass(
      BuildContext context,
      String classId,
      ) async {

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Class"),
        content: const Text(
          "Are you sure you want to delete this class?",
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
          .collection("classes")
          .doc(classId)
          .delete();

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Class deleted successfully",
            ),
          ),
        );

      }

    }

  }

}