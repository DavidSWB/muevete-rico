import 'package:flutter/material.dart';

class MySecondarytext extends StatelessWidget {
  final String text;

  const MySecondarytext({
    super.key,
    required this.text
    });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.grey,
        fontSize: 16
      ),
    );
  }
}