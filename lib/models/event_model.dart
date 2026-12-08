class EventModel {
  final String id;
  final String title;
  final String venue;
  final String date;

  EventModel({
    required this.id,
    required this.title,
    required this.venue,
    required this.date,
  });

  factory EventModel.fromMap(
      Map<String, dynamic> map,
      String id) {
    return EventModel(
      id: id,
      title: map["title"],
      venue: map["venue"],
      date: map["date"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "venue": venue,
      "date": date,
    };
  }
}