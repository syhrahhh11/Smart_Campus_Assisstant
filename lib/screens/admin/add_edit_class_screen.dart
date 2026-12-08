import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddEditClassScreen extends StatefulWidget {
  final String? classId;
  final Map<String, dynamic>? classData;

  const AddEditClassScreen({
    super.key,
    this.classId,
    this.classData,
  });

  @override
  State<AddEditClassScreen> createState() =>
      _AddEditClassScreenState();
}

class _AddEditClassScreenState
    extends State<AddEditClassScreen> {

  final _formKey = GlobalKey<FormState>();

  bool loading = false;

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final classController =
  TextEditingController();

  String programme =
      "Bachelor of Software Development";

  String year = "Year 1";

  String semester = "Semester 1";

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
      widget.classId != null;

  @override
  void initState() {

    super.initState();

    if (isEdit) {

      final data = widget.classData!;

      classController.text =
          data["className"] ?? "";

      programme =
          data["programme"] ??
              programme;

      year =
          data["year"] ??
              year;

      semester =
          data["semester"] ??
              semester;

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

            isEdit

                ? "Edit Class"

                : "Add Class",

          ),

        ),

        body: Form(

          key: _formKey,

          child: ListView(

            padding:
            const EdgeInsets.all(20),

            children: [

            const Icon(

            Icons.groups,

            size: 75,

            color: Colors.black,

          ),

          const SizedBox(height: 30),

          TextFormField(
            controller: classController,
            decoration: const InputDecoration(
              labelText: "Class Name",
              prefixIcon: Icon(Icons.groups),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Please enter class name";
              }
              return null;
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
              prefixIcon: Icon(Icons.menu_book),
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
                    ? "UPDATE CLASS"
                    : "SAVE CLASS",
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
                        .collection("classes")
                        .doc(widget.classId)
                        .update({

                      "className": classController.text.trim(),

                      "programme": programme,

                      "year": year,

                      "semester": semester,

                    });

                  } else {

                    await firestore
                        .collection("classes")
                        .add({

                      "className": classController.text.trim(),

                      "programme": programme,

                      "year": year,

                      "semester": semester,

                      "studentCount": 0,

                      "createdAt":
                      FieldValue.serverTimestamp(),

                    });

                  }

                  if (mounted) {

                    ScaffoldMessenger.of(context).showSnackBar(

                      SnackBar(

                        content: Text(

                          isEdit
                              ? "Class updated successfully"
                              : "Class added successfully",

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