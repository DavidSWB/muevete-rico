import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:muevete_rico_mark_1/components/my_button.dart';
import 'package:muevete_rico_mark_1/components/my_medium_date_box.dart';
import 'package:muevete_rico_mark_1/pages/question_page.dart';

class MyHomePage extends StatelessWidget { 
  void goToPage(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }
  
  // o StatefulWidget si necesitas más estado
  @override
  
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // Diálogo de confirmación
              final bool? confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Cerrar sesión'),
                  content: const Text('¿Estás seguro de que deseas salir?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Salir'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await FirebaseAuth.instance.signOut();
              }
            },
          ),
          MyButton(
            text: 'Test',
            onTap: () => goToPage(context, QuestionPage()),
          ),
        ],
      ),
      body: Column(
        children: [
          Row(
            children: [
              MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'done'),
              MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'today'),
              MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'not-done'),
              MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'not-done'),
              MyMediumDateBox(weekDay: 'Lun', date: 5, state: 'not-done'),
            ],
          )
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        currentIndex: 0,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.run_circle_outlined), label: "Activity"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outlined), label: "Profile"),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: "Settings"),
        ]
      ),
    );
  }
}