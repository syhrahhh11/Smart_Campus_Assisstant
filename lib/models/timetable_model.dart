class TimetableModel {
  final String subject;
  final String lecturer;
  final String venue;
  final String time;

  TimetableModel({
    required this.subject,
    required this.lecturer,
    required this.venue,
    required this.time,
  });

  factory TimetableModel.fromMap(Map<String, dynamic> map) {
    return TimetableModel(
      subject: map["subject"],
      lecturer: map["lecturer"],
      venue: map["venue"],
      time: map["time"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "subject": subject,
      "lecturer": lecturer,
      "venue": venue,
      "time": time,
    };
  }
}