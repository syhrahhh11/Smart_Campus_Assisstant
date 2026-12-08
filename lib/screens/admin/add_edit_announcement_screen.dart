import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddEditAnnouncementScreen extends StatefulWidget {
  final String? announcementId;
  final Map<String, dynamic>? announcementData;

  const AddEditAnnouncementScreen({
    super.key,
    this.announcementId,
    this.announcementData,
  });

  @override
  State<AddEditAnnouncementScreen> createState() =>
      _AddEditAnnouncementScreenState();
}

class _AddEditAnnouncementScreenState
    extends State<AddEditAnnouncementScreen> {

  final _formKey = GlobalKey<FormState>();

  bool loading = false;

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  bool get isEdit => widget.announcementId != null;

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      final data = widget.announcementData!;
      titleController.text = data["title"] ?? "";
      descriptionController.text = data["description"] ?? "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          isEdit ? "Edit Announcement" : "Add Announcement",
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [

            const Icon(
              Icons.campaign,
              size: 70,
              color: Colors.black,
            ),

            const SizedBox(height: 30),

            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Title",
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Please enter a title";
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: descriptionController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: "Description",
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Please enter a description";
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
                    : Icon(isEdit ? Icons.save : Icons.add),
                label: Text(
                  loading
                      ? "Please Wait..."
                      : isEdit
                          ? "UPDATE ANNOUNCEMENT"
                          : "SAVE ANNOUNCEMENT",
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

                          final data = {
                            "title": titleController.text.trim(),
                            "description":
                                descriptionController.text.trim(),
                            "date": DateTime.now().toIso8601String(),
                            "updatedAt": FieldValue.serverTimestamp(),
                          };

                          if (isEdit) {

                            await firestore
                                .collection("announcements")
                                .doc(widget.announcementId)
                                .update(data);

                          } else {

                            data["createdAt"] =
                                FieldValue.serverTimestamp();

                            await firestore
                                .collection("announcements")
                                .add(data);

                          }

                          if (mounted) {

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEdit
                                      ? "Announcement updated successfully"
                                      : "Announcement added successfully",
                                ),
                              ),
                            );

                            Navigator.pop(context);

                          }

                        } catch (e) {

                          if (mounted) {

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );

                          }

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
    );
  }
}
