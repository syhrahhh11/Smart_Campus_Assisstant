import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../config/rainbow_background.dart';
import '../../widgets/student_drawer.dart';
import 'qr_scanner_page.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  bool loading = false;
  bool success = false;
  String statusMessage = "";
  String? markedStatus; // "Present" or "Late"

  Future<void> _scanAndMarkAttendance() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScannerPage()),
    );

    if (code == null) return;

    setState(() {
      loading = true;
      statusMessage = "";
      markedStatus = null;
    });

    try {
      final sessionDoc =
      await firestore.collection("attendance_sessions").doc(code).get();

      if (!sessionDoc.exists) {
        setState(() {
          loading = false;
          success = false;
          statusMessage = "Invalid or expired QR code.";
        });
        return;
      }

      final session = sessionDoc.data()!;
      final uid = auth.currentUser!.uid;
      final docId = "${code}_$uid";

      final existing =
      await firestore.collection("attendance").doc(docId).get();

      if (existing.exists) {
        final existingStatus = existing.data()?["status"] ?? "recorded";
        setState(() {
          loading = false;
          success = true;
          markedStatus = existingStatus;
          statusMessage = "You already marked attendance for this session ($existingStatus).";
        });
        return;
      }

      final userDoc = await firestore.collection("users").doc(uid).get();
      final userData = userDoc.data() ?? {};

      // Work out Present vs Late based on the session's start time
      final now = DateTime.now();
      String status = "Present";

      final startTimeStr = session["startTime"] as String?;
      if (startTimeStr != null && startTimeStr.contains(":")) {
        final parts = startTimeStr.split(":");
        final startDateTime = DateTime(
          now.year,
          now.month,
          now.day,
          int.parse(parts[0]),
          int.parse(parts[1]),
        );

        final thresholdMinutes = session["lateThresholdMinutes"] ?? 15;
        final cutoff = startDateTime.add(Duration(minutes: thresholdMinutes));

        if (now.isAfter(cutoff)) {
          status = "Late";
        }
      }

      final scanTimeFormatted =
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

      await firestore.collection("attendance").doc(docId).set({
        "sessionId": code,
        "uid": uid,
        "studentName": userData["fullName"] ?? "Unknown",
        "matricNo": userData["matricNo"] ?? "-",
        "class": session["class"] ?? "",
        "subject": session["subject"] ?? "",
        "status": status,
        "time": scanTimeFormatted,
        "timestamp": FieldValue.serverTimestamp(),
      });

      setState(() {
        loading = false;
        success = true;
        markedStatus = status;
        statusMessage = status == "Present"
            ? "Attendance recorded successfully!"
            : "Attendance recorded — you were marked Late.";
      });
    } catch (e) {
      setState(() {
        loading = false;
        success = false;
        statusMessage = "Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = markedStatus == "Late" ? Colors.orange : Colors.green;

    return Scaffold(
      drawer: const StudentDrawer(),
      appBar: AppBar(
        title: const Text("QR Attendance"),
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
          child: Column(
            children: [
              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.qr_code_scanner,
                      size: 90,
                      color: Colors.deepPurple,
                    ),
                    SizedBox(height: 15),
                    Text(
                      "Scan Lecturer QR Code",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text("Attendance will be recorded automatically."),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.deepPurple,
                  ),
                  icon: loading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.camera_alt),
                  label: Text(
                    loading ? "Please Wait..." : "OPEN QR SCANNER",
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  onPressed: loading ? null : _scanAndMarkAttendance,
                ),
              ),

              const SizedBox(height: 30),

              if (statusMessage.isNotEmpty)
                Card(
                  color: success ? statusColor.withValues(alpha: 0.1) : Colors.red.shade50,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: success ? statusColor : Colors.red,
                      child: Icon(
                        success
                            ? (markedStatus == "Late" ? Icons.access_time : Icons.check)
                            : Icons.error_outline,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      success
                          ? (markedStatus == "Late" ? "Marked Late" : "Attendance Recorded")
                          : "Notice",
                    ),
                    subtitle: Text(statusMessage),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}