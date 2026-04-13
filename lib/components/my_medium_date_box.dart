import 'package:flutter/material.dart';

class MyMediumDateBox extends StatelessWidget {

  final String weekDay;
  final int date;
  final String state;

  const MyMediumDateBox({
    super.key,
    required this.weekDay,
    required this.date,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    switch (state){
      case 'done':
      backgroundColor = const Color(0xff7CFE1A); 
      textColor = const Color(0xff7A7A7A);
      break;

      case 'today':
      backgroundColor = const Color(0xff33C9FF);
      textColor = Colors.white;
      break;  

      case 'not-done':
      default:
      backgroundColor = const Color(0xffF1F3FA); 
      textColor = const Color(0xff9E9E9E);
      break;

   
    }

    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(15),

      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(3.0),
            child: Text(
              weekDay,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(3.0),
            child: Text(
              date.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: state == 'today' ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),           
            ),
          )
        ],
      ),
    );
  }
}