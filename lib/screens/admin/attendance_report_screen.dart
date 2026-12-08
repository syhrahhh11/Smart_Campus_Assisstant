import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

import '../../services/class_service.dart';
import '../../widgets/admin_drawer.dart';

class AttendanceReportScreen extends StatefulWidget {
  const AttendanceReportScreen({super.key});

  @override
  State<AttendanceReportScreen> createState() => _AttendanceReportScreenState();
}

class _AttendanceReportScreenState extends State<AttendanceReportScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final ClassService classService = ClassService();

  String selectedClass = "All";
  String selectedStatus = "All";

  final searchController = TextEditingController();

  final statusList = ["All", "Present", "Late", "Absent"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AdminDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        centerTitle: true,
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
        title: const Text("Attendance Report"),
      ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.rainbowGradient,
          ),
          child: Column(
            children: [
              const SizedBox(height: 15),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: classService.getClasses(),
                    builder: (context, snapshot) {
                      final classList = ["All"];

                      if (snapshot.hasData) {
                        classList.addAll(
                          snapshot.data!.docs.map((e) => e["className"].toString()),
                        );
                      }

                      if (!classList.contains(selectedClass)) {
                        selectedClass = "All";
                      }

                      return DropdownButtonFormField<String>(
                        initialValue: selectedClass,
                        decoration: const InputDecoration(
                          labelText: "Class",
                          prefixIcon: Icon(Icons.school),
                          border: OutlineInputBorder(),
                        ),
                        items: classList.map((item) {
                          return DropdownMenuItem(value: item, child: Text(item));
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedClass = value!;
                          });
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: selectedStatus,
                    decoration: const InputDecoration(
                      labelText: "Status",
                      prefixIcon: Icon(Icons.fact_check),
                      border: OutlineInputBorder(),
                    ),
                    items: statusList.map((item) {
                      return DropdownMenuItem(value: item, child: Text(item));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedStatus = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search student...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    setState(() {});
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (_) {
                setState(() {});
              },
            ),
          ),

          const SizedBox(height: 15),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore.collection("attendance").snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No attendance record found.",
                      style: TextStyle(fontSize: 16),
                    ),
                  );
                }

                var attendance = snapshot.data!.docs;

                attendance = attendance.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  final studentName = (data["studentName"] ?? "").toString().toLowerCase();
                  final className = data["class"] ?? "";
                  final status = data["status"] ?? "";
                  final search = searchController.text.trim().toLowerCase();

                  final matchSearch = studentName.contains(search);
                  final matchClass = selectedClass == "All" || className == selectedClass;
                  final matchStatus = selectedStatus == "All" || status == selectedStatus;

                  return matchSearch && matchClass && matchStatus;
                }).toList();

                // Sort by class, then by student name within each class
                attendance.sort((a, b) {
                  final dataA = a.data() as Map<String, dynamic>;
                  final dataB = b.data() as Map<String, dynamic>;

                  final classCompare =
                  (dataA["class"] ?? "").toString().compareTo((dataB["class"] ?? "").toString());

                  if (classCompare != 0) return classCompare;

                  return (dataA["studentName"] ?? "")
                      .toString()
                      .compareTo((dataB["studentName"] ?? "").toString());
                });

                if (attendance.isEmpty) {
                  return const Center(child: Text("No matching attendance found."));
                }

                // Live counts based on the currently filtered list
                int presentCount = 0, lateCount = 0, absentCount = 0;
                for (final doc in attendance) {
                  final status = (doc.data() as Map<String, dynamic>)["status"];
                  if (status == "Present") presentCount++;
                  if (status == "Late") lateCount++;
                  if (status == "Absent") absentCount++;
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: summaryCard("Present", presentCount, Colors.green, Icons.check_circle),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: summaryCard("Late", lateCount, Colors.orange, Icons.access_time),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: summaryCard("Absent", absentCount, Colors.red, Icons.cancel),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: attendance.length,
                        itemBuilder: (context, index) {
                          final data = attendance[index].data() as Map<String, dynamic>;

                          // Insert a class header whenever the class changes
                          final showHeader = index == 0 ||
                              (attendance[index - 1].data() as Map<String, dynamic>)["class"] !=
                                  data["class"];

                          Color statusColor = Colors.grey;
                          if (data["status"] == "Present") statusColor = Colors.green;
                          if (data["status"] == "Late") statusColor = Colors.orange;
                          if (data["status"] == "Absent") statusColor = Colors.red;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (showHeader)
                                Padding(
                                  padding: const EdgeInsets.only(top: 10, bottom: 6),
                                  child: Text(
                                    data["class"] ?? "-",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              Card(
                                elevation: 3,
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: statusColor,
                                    child: const Icon(Icons.person, color: Colors.white),
                                  ),
                                  title: Text(
                                    data["studentName"] ?? "-",
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Matric : ${data["matricNo"] ?? "-"}"),
                                      Text("Subject : ${data["subject"] ?? "-"}"),
                                      Text("Time : ${data["time"] ?? "-"}"),
                                    ],
                                  ),
                                  trailing: Chip(
                                    backgroundColor: statusColor.withValues(alpha: 0.2),
                                    label: Text(
                                      data["status"] ?? "-",
                                      style: TextStyle(
                                        color: statusColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
            ],
          ),
        ),
    );
  }

  Widget summaryCard(String title, int count, Color color, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(
              count.toString(),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color),
            ),
            Text(title, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}