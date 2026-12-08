import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../config/app_colors.dart';

/// Whoever opens this screen and taps "Start Broadcasting" turns their
/// own phone into the bus's live GPS device — their real location is
/// pushed to Firestore every few seconds and shown on the live map to
/// everyone else (students + admin) until they tap "Stop".
class DriverBroadcastScreen extends StatefulWidget {
  const DriverBroadcastScreen({super.key});

  @override
  State<DriverBroadcastScreen> createState() => _DriverBroadcastScreenState();
}

class _DriverBroadcastScreenState extends State<DriverBroadcastScreen> {
  final firestore = FirebaseFirestore.instance;

  String? selectedBusId;
  String? selectedBusName;
  bool broadcasting = false;
  StreamSubscription<Position>? positionSub;
  Position? lastPosition;

  @override
  void dispose() {
    positionSub?.cancel();
    super.dispose();
  }

  Future<bool> _ensurePermission() async {
    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Location permission is required to broadcast."),
          ),
        );
      }
      return false;
    }

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please turn on Location/GPS on this device."),
          ),
        );
      }
      return false;
    }

    return true;
  }

  Future<void> _startBroadcasting() async {
    if (selectedBusId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select which bus you're driving first.")),
      );
      return;
    }

    final ok = await _ensurePermission();
    if (!ok) return;

    setState(() {
      broadcasting = true;
    });

    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // update every ~5 metres moved
    );

    positionSub = Geolocator.getPositionStream(locationSettings: settings)
        .listen((position) async {

      debugPrint("GPS position received: ${position.latitude}, ${position.longitude}");

      setState(() {
        lastPosition = position;
      });

      try {
        await firestore.collection("buses").doc(selectedBusId).update({
          "lat": position.latitude,
          "lng": position.longitude,
          "locationUpdatedAt": FieldValue.serverTimestamp(),
        });
        debugPrint("Firestore update succeeded for $selectedBusId");
      } catch (e) {
        debugPrint("Firestore update FAILED: $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to save location: $e")),
          );
        }
      }

    }, onError: (error) {
      debugPrint("GPS stream error: $error");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("GPS error: $error")),
        );
      }
    });
  }

  Future<void> _stopBroadcasting() async {
    await positionSub?.cancel();
    positionSub = null;

    setState(() {
      broadcasting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Driver Mode"),
        centerTitle: true,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.rainbowGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "Carry this device on the bus (or with you while "
                      "testing). Your real GPS location will be sent live "
                      "to Firestore and shown on the map to admin and "
                      "students.",
                  style: TextStyle(color: Colors.black87),
                ),

                const SizedBox(height: 20),

                StreamBuilder<QuerySnapshot>(
                  stream: firestore.collection("buses").snapshots(),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return const Text(
                        "No buses found. Add one in Manage Bus Tracker first.",
                        style: TextStyle(color: Colors.black87),
                      );
                    }

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedBusId,
                        decoration: const InputDecoration(
                          labelText: "Which bus are you driving?",
                          border: InputBorder.none,
                        ),
                        items: docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return DropdownMenuItem(
                            value: doc.id,
                            child: Text(data["bus"] ?? doc.id),
                          );
                        }).toList(),
                        onChanged: broadcasting
                            ? null
                            : (value) {
                          final doc = docs.firstWhere((d) => d.id == value);
                          setState(() {
                            selectedBusId = value;
                            selectedBusName =
                            (doc.data() as Map<String, dynamic>)["bus"];
                          });
                        },
                      ),
                    );
                  },
                ),

                const SizedBox(height: 30),

                if (broadcasting) ...[
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Broadcasting as $selectedBusName",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  if (lastPosition != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      "Last sent: ${lastPosition!.latitude.toStringAsFixed(5)}, "
                          "${lastPosition!.longitude.toStringAsFixed(5)}",
                      style: const TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ],
                ],

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: broadcasting ? Colors.red : Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(broadcasting ? Icons.stop : Icons.play_arrow),
                    label: Text(
                      broadcasting ? "STOP BROADCASTING" : "START BROADCASTING",
                    ),
                    onPressed:
                    broadcasting ? _stopBroadcasting : _startBroadcasting,
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}