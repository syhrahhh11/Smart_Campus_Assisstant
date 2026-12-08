import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/class_service.dart';

class AddEditTimetableScreen extends StatefulWidget {
  final String? timetableId;
  final Map<String, dynamic>? timetableData;

  const AddEditTimetableScreen({
    super.key,
    this.timetableId,
    this.timetableData,
  });

  @override
  State<AddEditTimetableScreen> createState() =>
      _AddEditTimetableScreenState();
}

class _AddEditTimetableScreenState
    extends State<AddEditTimetableScreen> {

  final _formKey = GlobalKey<FormState>();

  bool loading = false;

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final ClassService classService = ClassService();

  final subjectController = TextEditingController();

  final lecturerController = TextEditingController();

  final venueController = TextEditingController();

  String day = "Monday";

  String startTime = "08:00 AM";

  String endTime = "10:00 AM";

  String studentClass = "SD2201";

  final dayList = [

    "Sunday",

    "Monday",

    "Tuesday",

    "Wednesday",

    "Thursday",

  ];

  bool get isEdit =>
      widget.timetableId != null;

  @override
  void initState() {

    super.initState();

    if (isEdit) {

      final data = widget.timetableData!;

      subjectController.text =
          data["subject"] ?? "";

      lecturerController.text =
          data["lecturer"] ?? "";

      venueController.text =
          data["venue"] ?? "";

      day =
          data["day"] ?? day;

      startTime =
          data["startTime"] ?? startTime;

      endTime =
          data["endTime"] ?? endTime;

      studentClass =
          data["class"] ?? studentClass;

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

                ? "Edit Timetable"

                : "Add Timetable",

          ),

        ),

        body: Form(

          key: _formKey,

          child: ListView(

            padding: const EdgeInsets.all(20),

            children: [

            const Icon(

            Icons.schedule,

            size: 70,

            color: Colors.black,

          ),

          const SizedBox(height: 30),

          TextFormField(
            controller: subjectController,
            decoration: const InputDecoration(
              labelText: "Subject",
              prefixIcon: Icon(Icons.book),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Please enter subject";
              }
              return null;
            },
          ),

          const SizedBox(height: 20),

          TextFormField(
            controller: lecturerController,
            decoration: const InputDecoration(
              labelText: "Lecturer",
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Please enter lecturer name";
              }
              return null;
            },
          ),

          const SizedBox(height: 20),

          TextFormField(
            controller: venueController,
            decoration: const InputDecoration(
              labelText: "Venue",
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Please enter venue";
              }
              return null;
            },
          ),

          const SizedBox(height: 20),

          DropdownButtonFormField<String>(
            initialValue: day,
            decoration: const InputDecoration(
              labelText: "Day",
              prefixIcon: Icon(Icons.calendar_today),
              border: OutlineInputBorder(),
            ),
            items: dayList.map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                day = value!;
              });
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
                      !classList.contains(studentClass)) {
                    studentClass = classList.first;
                  }

                  return DropdownButtonFormField<String>(
                    initialValue:
                    classList.isEmpty ? null : studentClass,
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
                        studentClass = value!;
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
            controller: TextEditingController(text: startTime),
            readOnly: true,
            decoration: const InputDecoration(
              labelText: "Start Time",
              prefixIcon: Icon(Icons.access_time),
              border: OutlineInputBorder(),
            ),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 8, minute: 0),
              );

              if (picked != null) {
                setState(() {
                  startTime = picked.format(context);
                });
              }
            },
          ),

          const SizedBox(height: 20),

          TextFormField(
            controller: TextEditingController(text: endTime),
            readOnly: true,
            decoration: const InputDecoration(
              labelText: "End Time",
              prefixIcon: Icon(Icons.schedule),
              border: OutlineInputBorder(),
            ),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 10, minute: 0),
              );

              if (picked != null) {
                setState(() {
                  endTime = picked.format(context);
                });
              }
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
                    ? "UPDATE TIMETABLE"
                    : "SAVE TIMETABLE",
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
                        .collection("timetable")
                        .doc(widget.timetableId)
                        .update({

                      "subject": subjectController.text.trim(),

                      "lecturer": lecturerController.text.trim(),

                      "venue": venueController.text.trim(),

                      "day": day,

                      "startTime": startTime,

                      "endTime": endTime,

                      "class": studentClass,

                    });

                  } else {

                    await firestore
                        .collection("timetable")
                        .add({

                      "subject": subjectController.text.trim(),

                      "lecturer": lecturerController.text.trim(),

                      "venue": venueController.text.trim(),

                      "day": day,

                      "startTime": startTime,

                      "endTime": endTime,

                      "class": studentClass,

                      "createdAt": FieldValue.serverTimestamp(),

                    });

                  }

                  if (mounted) {

                    ScaffoldMessenger.of(context).showSnackBar(

                      SnackBar(

                        content: Text(

                          isEdit
                              ? "Timetable updated successfully"
                              : "Timetable added successfully",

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