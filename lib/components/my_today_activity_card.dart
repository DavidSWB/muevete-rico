import 'package:flutter/material.dart';

class MyTodayActivityCard extends StatelessWidget {
  final String workoutName;
  const MyTodayActivityCard({
    required this.workoutName,
    super.key
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 380,
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Color(0xffDDF2FF),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.5),
            spreadRadius: 3,
            blurRadius: 7,
            offset: Offset(0, 3)
          )
        ],
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Text(
                  'Entranmiento de hoy',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 55,),

                Text(
                  workoutName,
                  style: TextStyle(
                    color: Color(0xffA3D2EF),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                )
                
              ],
            ),
          ),
          Icon(
            Icons.directions_run_sharp,
            size: 70,)
        ],
      ),
    );
  }
}