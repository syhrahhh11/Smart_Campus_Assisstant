class BusModel {
  final String bus;
  final String route;
  final String eta;
  final String status;

  BusModel({
    required this.bus,
    required this.route,
    required this.eta,
    required this.status,
  });

  factory BusModel.fromMap(Map<String, dynamic> map) {
    return BusModel(
      bus: map["bus"],
      route: map["route"],
      eta: map["eta"],
      status: map["status"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "bus": bus,
      "route": route,
      "eta": eta,
      "status": status,
    };
  }
}