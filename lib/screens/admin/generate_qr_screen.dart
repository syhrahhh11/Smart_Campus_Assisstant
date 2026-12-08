import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../config/rainbow_background.dart';
import '../../widgets/admin_drawer.dart';
import '../../services/class_service.dart';

class GenerateQrScreen extends StatefulWidget {
  const GenerateQrScreen({super.key});

  @override
  State<GenerateQrScreen> createState() => _GenerateQrScreenState();
}

class _GenerateQrScreenState extends State<GenerateQrScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final ClassService classService = ClassService();

  final subjectController = TextEditingController();
  final thresholdController = TextEditingController(text: "15");

  String? selectedClass;
  String? sessionId;
  TimeOfDay startTime = TimeOfDay.now();
  bool generating = false;
  bool closingSession = false;

  String get formattedStartTime =>
      "${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}";

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: startTime,
    );

    if (picked != null) {
      setState(() {
        startTime = picked;
      });
    }
  }

  Future<void> _generateSession() async {
    if (selectedClass == null || selectedClass!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a class first.")),
      );
      return;
    }

    if (subjectController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter the subject name.")),
      );
      return;
    }

    setState(() {
      generating = true;
    });

    try {
      final doc = await firestore.collection("attendance_sessions").add({
        "class": selectedClass,
        "subject": subjectController.text.trim(),
        "startTime": formattedStartTime,
        "lateThresholdMinutes": int.tryParse(thresholdController.text.trim()) ?? 15,
        "closed": false,
        "createdAt": FieldValue.serverTimestamp(),
      });

      setState(() {
        sessionId = doc.id;
        generating = false;
      });
    } catch (e) {
      setState(() {
        generating = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  Future<void> _markAbsenteesAndClose() async {
    if (sessionId == null || selectedClass == null) return;

    setState(() {
      closingSession = true;
    });

    try {
      // Get every student in this class
      final students = await firestore
          .collection("users")
          .where("role", isEqualTo: "student")
          .where("class", isEqualTo: selectedClass)
          .get();

      // Get everyone who already scanned for this session
      final existingAttendance = await firestore
          .collection("attendance")
          .where("sessionId", isEqualTo: sessionId)
          .get();

      final scannedUids = existingAttendance.docs
          .map((doc) => (doc.data())["uid"] as String?)
          .whereType<String>()
          .toSet();

      final batch = firestore.batch();
      int absentCount = 0;

      for (final studentDoc in students.docs) {
        final uid = studentDoc.id;

        if (!scannedUids.contains(uid)) {
          final data = studentDoc.data();

          final ref = firestore
              .collection("attendance")
              .doc("${sessionId}_$uid");

          batch.set(ref, {
            "sessionId": sessionId,
            "uid": uid,
            "studentName": data["fullName"] ?? "Unknown",
            "matricNo": data["matricNo"] ?? "-",
            "class": selectedClass,
            "subject": subjectController.text.trim(),
            "status": "Absent",
            "time": "-",
            "timestamp": FieldValue.serverTimestamp(),
          });

          absentCount++;
        }
      }

      await batch.commit();

      await firestore.collection("attendance_sessions").doc(sessionId).update({
        "closed": true,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              absentCount > 0
                  ? "Session closed. $absentCount student(s) marked Absent."
                  : "Session closed. Everyone already scanned.",
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }

    if (mounted) {
      setState(() {
        closingSession = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const AdminDrawer(),
      appBar: AppBar(
        title: const Text("Generate Attendance QR"),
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
      body: RainbowBackground(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            children: [
              StreamBuilder<QuerySnapshot>(
                stream: classService.getClasses(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final classList = snapshot.data!.docs
                      .map((e) => e["className"].toString())
                      .toList();

                  return DropdownButtonFormField<String>(
                    initialValue: selectedClass,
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
                        selectedClass = value;
                        sessionId = null;
                      });
                    },
                  );
                },
              ),

              const SizedBox(height: 16),

              TextField(
                controller: subjectController,
                decoration: const InputDecoration(
                  labelText: "Subject",
                  prefixIcon: Icon(Icons.book),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              InkWell(
                onTap: _pickStartTime,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: "Class Start Time",
                    prefixIcon: Icon(Icons.access_time),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(formattedStartTime),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: thresholdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Late After (minutes)",
                  helperText: "Scans after start time + this many minutes are marked Late",
                  prefixIcon: Icon(Icons.timer_outlined),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  icon: generating
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.qr_code),
                  label: Text(
                    generating ? "Generating..." : "GENERATE QR",
                  ),
                  onPressed: generating ? null : _generateSession,
                ),
              ),

              const SizedBox(height: 30),

              if (sessionId != null) ...[
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .1),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                    child: QrImageView(
                      data: sessionId!,
                      size: 220,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Center(
                  child: Text(
                    "$selectedClass • ${subjectController.text.trim()}",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),

                const SizedBox(height: 4),

                Center(
                  child: Text(
                    "Starts $formattedStartTime • Late after ${thresholdController.text} min",
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    icon: closingSession
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Icon(Icons.event_busy),
                    label: Text(
                      closingSession
                          ? "Processing..."
                          : "Close Session & Mark Absentees",
                    ),
                    onPressed: closingSession ? null : _markAbsenteesAndClose,
                  ),
                ),

                const SizedBox(height: 8),

                const Center(
                  child: Text(
                    "Run this after class ends — anyone who hasn't scanned\nwill be marked Absent.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}