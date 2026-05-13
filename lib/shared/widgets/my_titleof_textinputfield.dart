import 'package:flutter/material.dart';

class MyTitleofTextinputfield extends StatelessWidget {
  const MyTitleofTextinputfield({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 26.0),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, color: Colors.black),
      ),
    );
  }
}
