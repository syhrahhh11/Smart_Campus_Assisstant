import 'package:flutter/material.dart';

import 'student_dashboard.dart';
import 'timetable_screen.dart';
import 'campus_map_screen.dart';
import 'profile_screen.dart';

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {

  int currentIndex = 0;

  final List<Widget> pages = const [

    StudentDashboard(),

    TimetableScreen(),

    CampusMapScreen(),

    ProfileScreen(),

  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: pages[currentIndex],

      bottomNavigationBar: NavigationBar(

        selectedIndex: currentIndex,

        onDestinationSelected: (index){

          setState(() {

            currentIndex = index;

          });

        },

        destinations: const [

          NavigationDestination(

            icon: Icon(Icons.home),

            label: "Home",

          ),

          NavigationDestination(

            icon: Icon(Icons.schedule),

            label: "Timetable",

          ),

          NavigationDestination(

            icon: Icon(Icons.map),

            label: "Campus",

          ),

          NavigationDestination(

            icon: Icon(Icons.person),

            label: "Profile",

          ),

        ],

      ),

    );

  }

}