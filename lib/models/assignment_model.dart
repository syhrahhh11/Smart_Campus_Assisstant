class AssignmentModel {

  String id;
  String title;
  String subject;
  String dueDate;
  bool completed;

  AssignmentModel({

    required this.id,
    required this.title,
    required this.subject,
    required this.dueDate,
    required this.completed,

  });

  factory AssignmentModel.fromMap(
      Map<String,dynamic> map,
      String id){

    return AssignmentModel(

      id:id,

      title:map["title"],

      subject:map["subject"],

      dueDate:map["dueDate"],

      completed:map["completed"],

    );

  }

  Map<String,dynamic> toMap(){

    return{

      "title":title,

      "subject":subject,

      "dueDate":dueDate,

      "completed":completed,

    };

  }

}