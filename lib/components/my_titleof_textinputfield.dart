import 'package:flutter/material.dart';

class MyTitleofTextinputfield extends StatelessWidget {
  final String text;

  const MyTitleofTextinputfield({
    super.key,
    required this.text
    });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 26.0), // Un pequeño ajuste si tu MyTextInputField tiene bordes
      child: Text(
        text,
        style: TextStyle(
          //fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.black,
        ),
      ),
    );
  }
}