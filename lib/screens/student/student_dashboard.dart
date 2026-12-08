import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../config/rainbow_background.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/gradient_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/student_drawer.dart';
import 'announcement_screen.dart';
import 'assignment_screen.dart';
import 'attendance_screen.dart';
import 'bus_tracker_screen.dart';
import 'event_screen.dart';
import 'timetable_screen.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {

  int pendingAssignments = 0;

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth auth =
      FirebaseAuth.instance;

  String fullName = "Student";
  String programme = "";
  String semester = "";
  String studentClass = "";
  String matricNo = "";

  String attendancePercent = "-";
  Map<String, dynamic>? todayClassData;
  Map<String, dynamic>? nextAssignmentData;

  String search = "";

  static const weekdayNames = [
    "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday",
  ];

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {

    final uid = auth.currentUser?.uid;

    if (uid == null) return;

    final doc = await firestore.collection("users").doc(uid).get();

    if (!mounted || !doc.exists) return;

    final data = doc.data()!;

    setState(() {
      fullName = data["fullName"] ?? "Student";
      programme = data["programme"] ?? "";
      semester = data["semester"] ?? "";
      studentClass = data["class"] ?? "";
      matricNo = data["matricNo"] ?? "";
    });

    // These all depend on knowing the student's class/matricNo,
    // so they only run after loadUser finishes.
    loadPendingAssignments();
    loadAttendancePercent();
    loadTodayClass();
    loadNextAssignment();

  }

  Future<void> loadPendingAssignments() async {

    final user = auth.currentUser;

    if (user == null) return;

    final assignments = await firestore
        .collection("assignments")
        .where("class", isEqualTo: studentClass)
        .get();

    final completed = await firestore
        .collection("assignment_progress")
        .where("studentId", isEqualTo: user.uid)
        .where("completed", isEqualTo: true)
        .get();

    if (!mounted) return;

    final completedIds = completed.docs
        .map((d) => (d.data())["assignmentId"] as String?)
        .whereType<String>()
        .toSet();

    final relevantCompleted = assignments.docs
        .where((d) => completedIds.contains(d.id))
        .length;

    setState(() {
      pendingAssignments = assignments.docs.length - relevantCompleted;
    });

  }

  Future<void> loadAttendancePercent() async {

    if (matricNo.isEmpty) return;

    final records = await firestore
        .collection("attendance")
        .where("matricNo", isEqualTo: matricNo)
        .get();

    if (!mounted) return;

    if (records.docs.isEmpty) {
      setState(() => attendancePercent = "N/A");
      return;
    }

    final present = records.docs
        .where((d) => (d.data())["status"] == "Present")
        .length;

    setState(() {
      attendancePercent =
      "${((present / records.docs.length) * 100).round()}%";
    });

  }

  Future<void> loadTodayClass() async {

    if (studentClass.isEmpty) return;

    final todayName = weekdayNames[DateTime.now().weekday - 1];

    final entries = await firestore
        .collection("timetable")
        .where("class", isEqualTo: studentClass)
        .where("day", isEqualTo: todayName)
        .get();

    if (!mounted || entries.docs.isEmpty) return;

    setState(() {
      todayClassData = entries.docs.first.data();
    });

  }

  Future<void> loadNextAssignment() async {

    if (studentClass.isEmpty) return;

    final assignments = await firestore
        .collection("assignments")
        .where("class", isEqualTo: studentClass)
        .orderBy("dueDate")
        .limit(1)
        .get();

    if (!mounted || assignments.docs.isEmpty) return;

    setState(() {
      nextAssignmentData = assignments.docs.first.data();
    });

  }

  @override
  Widget build(BuildContext context) {

    final quickAccessItems = [
      {
        "title": "Timetable",
        "subtitle": "Today's Class",
        "icon": Icons.schedule,
        "colors": const [Color(0xff7B61FF), Color(0xff42A5F5)],
        "page": const TimetableScreen(),
      },
      {
        "title": "Assignments",
        "subtitle": "$pendingAssignments Pending",
        "icon": Icons.assignment,
        "colors": const [Color(0xff43A047), Color(0xff66BB6A)],
        "page": const AssignmentScreen(),
      },
      {
        "title": "Attendance",
        "subtitle": "Scan QR",
        "icon": Icons.qr_code_scanner,
        "colors": const [Color(0xffFB8C00), Color(0xffFF7043)],
        "page": const AttendanceScreen(),
      },
      {
        "title": "Bus",
        "subtitle": "Track Shuttle",
        "icon": Icons.directions_bus,
        "colors": const [Color(0xffE91E63), Color(0xffAB47BC)],
        "page": const BusTrackerScreen(),
      },
    ];

    final filteredItems = search.isEmpty
        ? quickAccessItems
        : quickAccessItems
        .where((item) => (item["title"] as String)
        .toLowerCase()
        .contains(search.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,

      drawer: const StudentDrawer(),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text(
          "CampusBloom",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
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
        child: SingleChildScrollView(
          child: Column(
            children: [

              GradientHeader(
                title: "Good Morning 👋",
                subtitle: "Welcome back, $fullName",
                onNotificationTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AnnouncementScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [

                    Expanded(
                      child: StatCard(
                        title: "Attendance",
                        value: attendancePercent,
                        icon: Icons.fact_check,
                        color: Colors.green,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: StatCard(
                        title: "Assignments",
                        value: "$pendingAssignments",
                        icon: Icons.assignment,
                        color: Colors.orange,
                      ),
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xff9C88FF),
                            Color(0xffB39DDB),
                          ],
                        ),
                      ),
                      child: Row(
                        children: [

                          const CircleAvatar(
                            radius: 35,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.person,
                              size: 40,
                              color: Color(0xff6C63FF),
                            ),
                          ),

                          const SizedBox(width: 20),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                Text(
                                  fullName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                if (programme.isNotEmpty)
                                  Text(
                                    programme,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),

                                const SizedBox(height: 5),

                                if (semester.isNotEmpty)
                                  Text(
                                    "Semester $semester",
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),

                              ],
                            ),
                          ),

                          const Icon(
                            Icons.verified,
                            color: Colors.white,
                          ),

                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    TextField(
                      onChanged: (value) {
                        setState(() {
                          search = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: "Search campus services...",
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      "Quick Access",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    if (filteredItems.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text(
                            "No matching service found.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      GridView.count(

                        shrinkWrap: true,

                        physics:
                        const NeverScrollableScrollPhysics(),

                        crossAxisCount: 2,

                        crossAxisSpacing: 15,

                        mainAxisSpacing: 15,

                        childAspectRatio: 1,

                        children: filteredItems.map((item) {
                          return DashboardCard(
                            title: item["title"] as String,
                            subtitle: item["subtitle"] as String,
                            icon: item["icon"] as IconData,
                            colors: item["colors"] as List<Color>,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => item["page"] as Widget,
                                ),
                              );
                            },
                          );
                        }).toList(),

                      ),

                    const SizedBox(height: 30),

                    const Text(
                      "Today's Overview",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height:20),

                    const Text(
                      "Latest Announcement",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    StreamBuilder<QuerySnapshot>(
                      stream: firestore
                          .collection("announcements")
                          .orderBy("createdAt", descending: true)
                          .limit(1)
                          .snapshots(),
                      builder: (context, snapshot) {

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Card(
                            child: ListTile(
                              leading: Icon(Icons.campaign, color: Colors.orange),
                              title: Text("No announcements yet"),
                            ),
                          );
                        }

                        final data = snapshot.data!.docs.first.data()
                        as Map<String, dynamic>;

                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.campaign,
                              color: Colors.orange,
                            ),
                            title: Text(data["title"] ?? ""),
                            subtitle: Text(
                              data["description"] ?? "",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AnnouncementScreen(),
                                ),
                              );
                            },
                          ),
                        );

                      },
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      "Upcoming Event",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    StreamBuilder<QuerySnapshot>(
                      stream: firestore
                          .collection("events")
                          .where("eventDate",
                          isGreaterThanOrEqualTo: Timestamp.now())
                          .orderBy("eventDate")
                          .limit(1)
                          .snapshots(),
                      builder: (context, snapshot) {

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Card(
                            child: ListTile(
                              leading: Icon(Icons.event, color: Colors.purple),
                              title: Text("No upcoming events"),
                            ),
                          );
                        }

                        final data = snapshot.data!.docs.first.data()
                        as Map<String, dynamic>;

                        final eventDate =
                        (data["eventDate"] as Timestamp).toDate();

                        final dateLabel =
                            "${eventDate.day}/${eventDate.month}/${eventDate.year}";

                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.event,
                              color: Colors.purple,
                            ),
                            title: Text(data["title"] ?? ""),
                            subtitle: Text(
                              data["location"] != null
                                  ? "$dateLabel • ${data["location"]}"
                                  : dateLabel,
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const EventScreen(),
                                ),
                              );
                            },
                          ),
                        );

                      },
                    ),

                    const SizedBox(height: 15),

                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Icon(Icons.check, color: Colors.white),
                        ),
                        title: Text(
                          todayClassData?["subject"] ?? "No class today",
                        ),
                        subtitle: todayClassData != null
                            ? Text(
                          "${todayClassData!["startTime"] ?? "-"} - "
                              "${todayClassData!["venue"] ?? "-"} - "
                              "${todayClassData!["lecturer"] ?? "-"}",
                        )
                            : null,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.red,
                          child: Icon(Icons.assignment, color: Colors.white),
                        ),
                        title: Text(
                          nextAssignmentData?["title"] ?? "No assignments due",
                        ),
                        subtitle: nextAssignmentData != null
                            ? Text("Due: ${nextAssignmentData!["dueDate"] ?? "-"}")
                            : null,
                      ),
                    ),

                    const SizedBox(height: 30),

                  ],

                ),

              ),

            ],

          ),

        ),
      ),

    );

  }

}