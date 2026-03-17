import 'package:flutter/material.dart';

class MyHeadingOne extends StatelessWidget {
  final String text;

  const MyHeadingOne({
    super.key,
    required this.text
    });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 30,
        color: Colors.black,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}