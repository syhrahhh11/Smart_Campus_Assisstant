import 'package:flutter/material.dart';

class TimetableCard extends StatelessWidget {
  final String subject;
  final String time;
  final String lecturer;

  const TimetableCard({
    super.key,
    required this.subject,
    required this.time,
    required this.lecturer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.green,
          child: Icon(
            Icons.schedule,
            color: Colors.white,
          ),
        ),
        title: Text(subject),
        subtitle: Text("$time\n$lecturer"),
      ),
    );
  }
}