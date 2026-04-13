import 'package:flutter/material.dart';

class MyButton extends StatelessWidget {
  final String text;
  final Function()? onTap;
  final bool enabled;

  const MyButton({
    super.key,
    required this.text,
    required this.onTap,
    this.enabled = true,
    });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled? onTap : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 30, maxHeight: 60, minWidth: 100),
        padding: EdgeInsets.all(15),
        margin: EdgeInsets.symmetric(horizontal: 25),
        decoration: BoxDecoration(
          color: enabled? Color(0xFF48D0FE) : Color(0xFFF1F3FA),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: enabled? Colors.white : Color(0xFF9FA2AE),
                fontSize: 23,
                fontWeight: FontWeight.bold
                )),
          ),
        ),
      ),
    );
  }
}