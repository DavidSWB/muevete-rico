import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum CategoryType { workout, activePause }

class MyCategoryCard extends StatelessWidget {
  const MyCategoryCard({super.key, required this.type, this.onTap});

  final CategoryType type;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color background;
    final String title;

    switch (type) {
      case CategoryType.activePause:
        background = AppColors.cardBlue;
        title = 'Pausa Activa';
      case CategoryType.workout:
        background = AppColors.cardOrange;
        title = 'Entrenamiento';
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 270,
        width: 150,
        margin: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: background,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.5),
              spreadRadius: 2,
              blurRadius: 4,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
