import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../widgets/admin_drawer.dart';
import '../../config/app_colors.dart';
import 'driver_broadcast_screen.dart';
import 'admin_live_map_screen.dart';

class ManageBusScreen extends StatefulWidget {
  const ManageBusScreen({super.key});

  @override
  State<ManageBusScreen> createState() => _ManageBusScreenState();
}

class _ManageBusScreenState extends State<ManageBusScreen> {
  final firestore = FirebaseFirestore.instance;

  final statusOptions = ["On Time", "Delayed", "Cancelled"];
  final statusColors = {
    "On Time": Colors.green,
    "Delayed": Colors.orange,
    "Cancelled": Colors.red,
  };

  void _openForm({String? id, Map<String, dynamic>? existing}) {
    final busController = TextEditingController(text: existing?["bus"] ?? "");
    final routeController = TextEditingController(text: existing?["route"] ?? "");
    final etaController = TextEditingController(text: existing?["eta"] ?? "");
    String status = existing?["status"] ?? "On Time";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    id == null ? "Add Bus" : "Edit Bus",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: busController,
                    decoration: const InputDecoration(
                      labelText: "Bus Name (e.g. Bus A)",
                      prefixIcon: Icon(Icons.directions_bus),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: routeController,
                    decoration: const InputDecoration(
                      labelText: "Route (e.g. Faculty → Hostel)",
                      prefixIcon: Icon(Icons.alt_route),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: etaController,
                    decoration: const InputDecoration(
                      labelText: "ETA (e.g. 5 Minutes)",
                      prefixIcon: Icon(Icons.access_time),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(
                      labelText: "Status",
                      prefixIcon: Icon(Icons.info_outline),
                      border: OutlineInputBorder(),
                    ),
                    items: statusOptions.map((s) {
                      return DropdownMenuItem(value: s, child: Text(s));
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() => status = value!);
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        if (busController.text.trim().isEmpty) return;

                        final data = {
                          "bus": busController.text.trim(),
                          "route": routeController.text.trim(),
                          "eta": etaController.text.trim(),
                          "status": status,
                          "updatedAt": FieldValue.serverTimestamp(),
                        };

                        if (id == null) {
                          data["createdAt"] = FieldValue.serverTimestamp();
                          await firestore.collection("buses").add(data);
                        } else {
                          await firestore.collection("buses").doc(id).update(data);
                        }

                        if (context.mounted) Navigator.pop(context);
                      },
                      child: Text(id == null ? "Add Bus" : "Save Changes"),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _delete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Bus"),
        content: const Text("Are you sure you want to remove this bus entry?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AdminDrawer(),
      appBar: AppBar(
        title: const Text("Manage Bus Tracker"),
        centerTitle: true,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: "Live Map",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminLiveMapScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.gps_fixed),
            tooltip: "Driver Mode",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DriverBroadcastScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green,
        icon: const Icon(Icons.add),
        label: const Text("Add Bus"),
        onPressed: () => _openForm(),
      ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.rainbowGradient,
          ),
          child: StreamBuilder<QuerySnapshot>(
            stream: firestore.collection("buses").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No buses added yet."));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final color = statusColors[data["status"]] ?? Colors.grey;

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: color,
                            child: const Icon(Icons.directions_bus, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data["bus"] ?? "",
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Text("${data["route"] ?? ""}"),
                                Text("ETA: ${data["eta"] ?? "-"}"),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              data["status"] ?? "",
                              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                        ],
                      ),

                      const Divider(height: 28),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.edit),
                              label: const Text("Edit"),
                              onPressed: () => _openForm(id: doc.id, existing: data),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.delete),
                              label: const Text("Delete"),
                              onPressed: () => _delete(doc.id),
                            ),
                          ),
                        ],
                      ),

                    ],
                  ),
                ),
              );
            },
          );
        },
          ),
        ),
    );
  }
}