import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class MyQuizExercisePicture extends StatelessWidget {
  const MyQuizExercisePicture({super.key, required this.imagePath});
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      margin: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.softGrey,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.5),
            spreadRadius: 3,
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
        image: imagePath.isEmpty
            ? null
            : DecorationImage(
                image: AssetImage(imagePath),
                fit: BoxFit.contain,
              ),
      ),
    );
  }
}
