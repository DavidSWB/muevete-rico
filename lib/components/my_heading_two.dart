import 'package:flutter/material.dart';

class MyHeadingTwo extends StatelessWidget {
  final String text;

  const MyHeadingTwo({
    super.key,
    required this.text
    });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 21,
        color: Colors.black,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}