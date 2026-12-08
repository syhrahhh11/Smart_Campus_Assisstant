import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import '../../services/class_service.dart';

class AddEditAssignmentScreen extends StatefulWidget {

  final String? assignmentId;
  final Map<String, dynamic>? assignmentData;

  const AddEditAssignmentScreen({
    super.key,
    this.assignmentId,
    this.assignmentData,
  });

  @override
  State<AddEditAssignmentScreen> createState() =>
      _AddEditAssignmentScreenState();
}

class _AddEditAssignmentScreenState
    extends State<AddEditAssignmentScreen> {

  final _formKey = GlobalKey<FormState>();

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final ClassService classService =
  ClassService();

  bool loading = false;

  final titleController =
  TextEditingController();

  final subjectController =
  TextEditingController();

  final descriptionController =
  TextEditingController();

  String? attachmentBase64;
  String? attachmentName;

  String selectedClass = "";

  DateTime dueDate = DateTime.now();

  bool get isEdit =>
      widget.assignmentId != null;

  @override
  void initState() {

    super.initState();

    if (isEdit) {

      final data = widget.assignmentData!;

      titleController.text =
          data["title"] ?? "";

      subjectController.text =
          data["subject"] ?? "";

      descriptionController.text =
          data["description"] ?? "";

      attachmentBase64 = data["attachmentBase64"];
      attachmentName = data["attachmentName"];

      selectedClass =
          data["class"] ?? "";

      if (data["dueDate"] != null) {

        dueDate =
            DateTime.parse(
              data["dueDate"],
            );

      }

    }

  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png', 'ppt', 'pptx'],
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    final bytes = file.bytes;

    if (bytes == null) return;

    const maxSizeBytes = 700 * 1024;

    if (bytes.lengthInBytes > maxSizeBytes) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("File too large. Please choose a file under 700KB."),
          ),
        );
      }
      return;
    }

    setState(() {
      attachmentBase64 = base64Encode(bytes);
      attachmentName = file.name;
    });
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

        centerTitle: true,

        title: Text(

          isEdit

              ? "Edit Assignment"

              : "Add Assignment",

        ),

      ),

      body: Form(

        key: _formKey,

        child: ListView(

          padding:
          const EdgeInsets.all(20),

          children: [

            const Icon(

              Icons.assignment,

              size: 70,

              color: Colors.black,

            ),

            const SizedBox(height:30),

            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Assignment Title",
                prefixIcon: Icon(Icons.assignment),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Please enter assignment title";
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            StreamBuilder<QuerySnapshot>(
              stream: firestore.collection("subjects").snapshots(),
              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final subjects = snapshot.data!.docs
                    .map((e) => e["subjectName"].toString())
                    .toList();

                if (subjects.isNotEmpty &&
                    !subjects.contains(subjectController.text)) {
                  subjectController.text = subjects.first;
                }

                return DropdownButtonFormField<String>(
                  initialValue: subjects.isEmpty ? null : subjectController.text,
                  decoration: const InputDecoration(
                    labelText: "Subject",
                    prefixIcon: Icon(Icons.book),
                    border: OutlineInputBorder(),
                  ),
                  items: subjects.map((subject) {
                    return DropdownMenuItem(
                      value: subject,
                      child: Text(subject),
                    );
                  }).toList(),
                  onChanged: (value) {
                    subjectController.text = value!;
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please select a subject";
                    }
                    return null;
                  },
                );
              },
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Description",
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Please enter description";
                }
                return null;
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
                    !classList.contains(selectedClass)) {
                  selectedClass = classList.first;
                }

                return DropdownButtonFormField<String>(
                  initialValue:
                  classList.isEmpty ? null : selectedClass,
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
                      selectedClass = value!;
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
              readOnly: true,
              controller: TextEditingController(
                text:
                "${dueDate.day}/${dueDate.month}/${dueDate.year}",
              ),
              decoration: const InputDecoration(
                labelText: "Due Date",
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              onTap: () async {

                final picked = await showDatePicker(
                  context: context,
                  initialDate: dueDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2035),
                );

                if (picked != null) {
                  setState(() {
                    dueDate = picked;
                  });
                }

              },
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.attach_file),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          attachmentName ?? "No file attached",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: attachmentName == null ? Colors.grey : Colors.black87,
                            fontWeight: attachmentName == null ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                      ),
                      if (attachmentName != null)
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red, size: 20),
                          onPressed: () {
                            setState(() {
                              attachmentBase64 = null;
                              attachmentName = null;
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.upload_file),
                      label: Text(attachmentName == null ? "Attach File" : "Replace File"),
                      onPressed: _pickAttachment,
                    ),
                  ),
                ],
              ),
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
                  isEdit ? Icons.save : Icons.add,
                ),
                label: Text(
                  loading
                      ? "Please Wait..."
                      : isEdit
                      ? "UPDATE ASSIGNMENT"
                      : "SAVE ASSIGNMENT",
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

                    final assignmentData = {

                      "title": titleController.text.trim(),

                      "subject": subjectController.text.trim(),

                      "description":
                      descriptionController.text.trim(),

                      "class": selectedClass,

                      "dueDate":
                      dueDate.toIso8601String(),

                      "attachmentBase64": attachmentBase64,

                      "attachmentName": attachmentName,

                      "updatedAt":
                      FieldValue.serverTimestamp(),

                    };

                    if (isEdit) {

                      await firestore
                          .collection("assignments")
                          .doc(widget.assignmentId)
                          .update(assignmentData);

                    } else {

                      assignmentData["createdAt"] =
                          FieldValue.serverTimestamp();

                      await firestore
                          .collection("assignments")
                          .add(assignmentData);

                    }

                    if (mounted) {

                      ScaffoldMessenger.of(context).showSnackBar(

                        SnackBar(

                          content: Text(

                            isEdit
                                ? "Assignment updated successfully"
                                : "Assignment added successfully",

                          ),

                        ),

                      );

                      Navigator.pop(context);

                    }

                  } catch (e) {

                    if (mounted) {

                      ScaffoldMessenger.of(context).showSnackBar(

                        SnackBar(
                          content: Text(e.toString()),
                        ),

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