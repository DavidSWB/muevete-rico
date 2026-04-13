import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';


class QuizOptionButton extends StatelessWidget {
  final bool isSelected;
  final String text;
  final VoidCallback onTap;

  const QuizOptionButton({
    super.key,
    required this.isSelected,
    required this.text,
    required this.onTap,
  });


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected? Color(0xFF48D0FE) : Color(0xFFF1F3FA),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            softWrap: true,
            style: TextStyle(
              color: isSelected? Colors.white : Color(0xFF9FA2AE),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
