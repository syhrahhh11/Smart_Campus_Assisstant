import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../widgets/student_drawer.dart';

class CampusMapScreen extends StatefulWidget {
  const CampusMapScreen({super.key});

  @override
  State<CampusMapScreen> createState() => _CampusMapScreenState();
}

class _CampusMapScreenState extends State<CampusMapScreen> {

  GoogleMapController? mapController;

  final LatLng campusLocation =
  const LatLng(5.3945, 102.9904); // UniSZA Besut

  final Set<Marker> markers = {

    const Marker(
      markerId: MarkerId("faculty"),
      position: LatLng(5.3945,102.9904),
      infoWindow: InfoWindow(
        title: "Faculty",
        snippet: "Faculty of Informatics",
      ),
    ),

    const Marker(
      markerId: MarkerId("library"),
      position: LatLng(5.3952,102.9912),
      infoWindow: InfoWindow(
        title: "Library",
      ),
    ),

    const Marker(
      markerId: MarkerId("hostel"),
      position: LatLng(5.3936,102.9898),
      infoWindow: InfoWindow(
        title: "Student Hostel",
      ),
    ),

    const Marker(
      markerId: MarkerId("clinic"),
      position: LatLng(5.3960,102.9918),
      infoWindow: InfoWindow(
        title: "Campus Clinic",
      ),
    ),

    const Marker(
      markerId: MarkerId("bus"),
      position: LatLng(5.3940,102.9885),
      infoWindow: InfoWindow(
        title: "Bus Stop",
      ),
    ),

  };

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      drawer: const StudentDrawer(),

      appBar: AppBar(
        title: const Text("Campus Map"),
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
      ),

      body: GoogleMap(

        initialCameraPosition: CameraPosition(
          target: campusLocation,
          zoom: 16,
        ),

        markers: markers,

        myLocationEnabled: true,

        myLocationButtonEnabled: true,

        zoomControlsEnabled: false,

        onMapCreated: (controller){

          mapController = controller;

        },

      ),

    );

  }

}
