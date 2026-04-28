import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class MyTodayActivityCard extends StatelessWidget {
  const MyTodayActivityCard({
    super.key,
    required this.workoutName,
    this.onTap,
  });

  final String workoutName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 380,
        height: 190,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.cardBlue,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.5),
              spreadRadius: 3,
              blurRadius: 7,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  const Text(
                    'Entrenamiento de hoy',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 55),
                  Text(
                    workoutName,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.directions_run_sharp, size: 70),
          ],
        ),
      ),
    );
  }
}
