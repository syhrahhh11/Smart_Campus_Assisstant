import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddEditEventScreen extends StatefulWidget {
  final String? eventId;
  final Map<String, dynamic>? eventData;

  const AddEditEventScreen({
    super.key,
    this.eventId,
    this.eventData,
  });

  @override
  State<AddEditEventScreen> createState() => _AddEditEventScreenState();
}

class _AddEditEventScreenState extends State<AddEditEventScreen> {
  final _formKey = GlobalKey<FormState>();

  bool loading = false;

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final titleController = TextEditingController();
  final venueController = TextEditingController();

  DateTime eventDate = DateTime.now();

  static const months = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December",
  ];

  bool get isEdit => widget.eventId != null;

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      final data = widget.eventData!;
      titleController.text = data["title"] ?? "";
      venueController.text = data["venue"] ?? "";

      final existingDate = data["date"];
      if (existingDate != null) {
        final parsed = _tryParseDate(existingDate.toString());
        if (parsed != null) eventDate = parsed;
      }
    }
  }

  DateTime? _tryParseDate(String value) {
    try {
      final parts = value.split(" ");
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = months.indexOf(parts[1]) + 1;
        final year = int.parse(parts[2]);
        if (month > 0) return DateTime(year, month, day);
      }
    } catch (_) {}
    return null;
  }

  String get formattedDate =>
      "${eventDate.day} ${months[eventDate.month - 1]} ${eventDate.year}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(isEdit ? "Edit Event" : "Add Event"),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(
              Icons.event,
              size: 70,
              color: Colors.black,
            ),

            const SizedBox(height: 30),

            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Event Title",
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Please enter an event title";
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
                if (value == null || value.trim().isEmpty) {
                  return "Please enter a venue";
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            TextFormField(
              readOnly: true,
              controller: TextEditingController(text: formattedDate),
              decoration: const InputDecoration(
                labelText: "Event Date",
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: eventDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                );

                if (picked != null) {
                  setState(() {
                    eventDate = picked;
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
                    : Icon(isEdit ? Icons.save : Icons.add),
                label: Text(
                  loading
                      ? "Please Wait..."
                      : isEdit
                      ? "UPDATE EVENT"
                      : "SAVE EVENT",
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
                      "venue": venueController.text.trim(),
                      "date": formattedDate,
                      "updatedAt": FieldValue.serverTimestamp(),
                    };

                    if (isEdit) {
                      await firestore
                          .collection("events")
                          .doc(widget.eventId)
                          .update(data);
                    } else {
                      data["createdAt"] = FieldValue.serverTimestamp();

                      await firestore.collection("events").add(data);
                    }

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEdit
                                ? "Event updated successfully"
                                : "Event added successfully",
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