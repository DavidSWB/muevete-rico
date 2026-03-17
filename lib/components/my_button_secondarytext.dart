import 'package:flutter/material.dart';

class MyButtonSecondarytext extends StatelessWidget {
  final String text;
  final Function()? onTap;

  const MyButtonSecondarytext({
    super.key,
    required this.text,
    required this.onTap,
    });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey,
          fontSize: 16
        ),
      ),
    );
  }
}