import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../widgets/admin_drawer.dart';
import 'add_edit_announcement_screen.dart';
import '../../config/app_colors.dart';

class ManageAnnouncementsScreen extends StatefulWidget {
  const ManageAnnouncementsScreen({super.key});

  @override
  State<ManageAnnouncementsScreen> createState() =>
      _ManageAnnouncementsScreenState();
}

class _ManageAnnouncementsScreenState
    extends State<ManageAnnouncementsScreen> {

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final searchController = TextEditingController();
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AdminDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text("Manage Announcements"),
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green,
        icon: const Icon(Icons.campaign),
        label: const Text("Add New"),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddEditAnnouncementScreen(),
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

              Padding(
                padding: const EdgeInsets.all(16),
      child: TextField(
        controller: searchController,
        decoration: InputDecoration(
          hintText: "Search announcements...",
          prefixIcon: const Icon(Icons.search),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              searchController.clear();
              setState(() {
                searchQuery = "";
              });
            },
          )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) {
          setState(() {
            searchQuery = value.toLowerCase();
          });
        },
      ),
    ),

    Expanded(
    child: StreamBuilder<QuerySnapshot>(
    stream: firestore
        .collection("announcements")
        .orderBy("createdAt", descending: true)
        .snapshots(),
    builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No announcements yet.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

    var docs = snapshot.data!.docs;

    if (searchQuery.isNotEmpty) {
    docs = docs.where((doc) {
    final data = doc.data() as Map<String, dynamic>;
    final title = (data["title"] ?? "").toString().toLowerCase();
    return title.contains(searchQuery);
    }).toList();
    }

    if (docs.isEmpty) {
    return const Center(
    child: Text(
    "No matching announcements found.",
    style: TextStyle(fontSize: 16, color: Colors.grey),
    ),
    );
    }

    return ListView.builder(
    padding: const EdgeInsets.all(16),
    itemCount: docs.length,
    itemBuilder: (context, index) {

    final doc = docs[index];
    final data = doc.data() as Map<String, dynamic>;

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [
                          const Icon(Icons.campaign, color: Colors.purple),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              data["title"] ?? "",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Text(data["description"] ?? ""),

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
                                    builder: (_) => AddEditAnnouncementScreen(
                                      announcementId: doc.id,
                                      announcementData: data,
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
                                deleteAnnouncement(context, doc.id);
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

  Future<void> deleteAnnouncement(
      BuildContext context, String announcementId) async {

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Announcement"),
        content: const Text(
          "Are you sure you want to delete this announcement?",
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

      await firestore.collection("announcements").doc(announcementId).delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Announcement deleted successfully")),
        );
      }

    }

  }

}
