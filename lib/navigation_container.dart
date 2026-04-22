import 'package:flutter/material.dart';
import 'package:muevete_rico_mark_1/pages/activity_page.dart';
import 'package:muevete_rico_mark_1/pages/home_page.dart';
import 'package:muevete_rico_mark_1/pages/profile_page.dart';
import 'package:muevete_rico_mark_1/pages/settings_page.dart';

class NavigationContainer extends StatefulWidget {
  @override
  State<NavigationContainer> createState() => _NavigationContainerState();
}

class _NavigationContainerState extends State<NavigationContainer> {
  int _currentIndex = 0;

  
  final List<Widget> _pages = [
    HomePage(),
    ActivityPage(), 
    ProfilePage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack( // IndexedStack mantiene el estado de las páginas al cambiar
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.run_circle_outlined), label: "Activity"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outlined), label: "Profile"),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: "Settings"),
        ],
      ),
    );
  }
}