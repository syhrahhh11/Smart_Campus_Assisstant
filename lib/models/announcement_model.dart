class AnnouncementModel {
  final String id;
  final String title;
  final String description;
  final String date;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
  });

  factory AnnouncementModel.fromMap(
      Map<String, dynamic> map,
      String id) {
    return AnnouncementModel(
      id: id,
      title: map["title"],
      description: map["description"],
      date: map["date"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "description": description,
      "date": date,
    };
  }
}