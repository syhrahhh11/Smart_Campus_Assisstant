import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../widgets/live_bus_map.dart';

class StudentLiveMapScreen extends StatelessWidget {
  const StudentLiveMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Bus Map"),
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
        child: const LiveBusMap(),
      ),
    );
  }
}