import 'package:flutter/material.dart';

class MyCategoryCard extends StatelessWidget {
  final String type;

  const MyCategoryCard({
    required this.type,   
    super.key
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    String title;

    switch (type){

      case 'active-pause':
      backgroundColor = const Color(0xffDDF2FF);
      title = 'Pausa Activa';
      break;

      case 'workout':
      default:
      backgroundColor = const Color(0xffFFE6D6);
      title = 'Entrenamiento';
        break;
    }
    return Container(
      height: 270,
      width: 150,
      margin: EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.5),
            spreadRadius: 2,
            blurRadius: 4,
            offset: Offset(0, 3)
          )
        ],
        
        image: DecorationImage(
          image: AssetImage(''),
          fit: BoxFit.contain,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                
              ),
            ),
          )
        ],
      ),
    );
  }
}