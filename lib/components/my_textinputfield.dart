import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MyTextInputField extends StatelessWidget {
  final controller;
  final String hintText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

    const MyTextInputField({
      super.key,
      required this.controller,
      required this.hintText,
      required this.obscureText,
      this.keyboardType, 
      this.inputFormatters, 
      });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        style: TextStyle(height: 1),
        decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey)
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color:Colors.blueAccent)
            ),
          hintText: hintText,
        ),
      ),
    );
  }
}