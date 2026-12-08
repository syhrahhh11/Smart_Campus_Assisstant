import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Shows every bus that currently has a lat/lng on a live map.
/// Both the admin and student screens embed this same widget so
/// they're always looking at the exact same real-time data.
class LiveBusMap extends StatelessWidget {
  const LiveBusMap({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case "On Time":
        return Colors.green;
      case "Delayed":
        return Colors.orange;
      case "Cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("buses").snapshots(),
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = (snapshot.data?.docs ?? [])
            .where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data["lat"] != null && data["lng"] != null;
        })
            .toList();

        if (docs.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                "No bus is currently broadcasting its location.\n"
                    "Ask the driver to start broadcasting from the admin app.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        final markers = docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;

          final lat = (data["lat"] as num).toDouble();
          final lng = (data["lng"] as num).toDouble();
          final color = _statusColor(data["status"] ?? "");

          return Marker(
            point: LatLng(lat, lng),
            width: 60,
            height: 60,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 3),
                    ],
                  ),
                  child: Text(
                    data["bus"] ?? "",
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                Icon(Icons.directions_bus, color: color, size: 32),
              ],
            ),
          );
        }).toList();

        final center = markers.first.point;

        return FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: 15,
          ),
          children: [
            TileLayer(
              urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
              userAgentPackageName: "com.campusbloom.app",
            ),
            MarkerLayer(markers: markers),
          ],
        );
      },
    );
  }
}