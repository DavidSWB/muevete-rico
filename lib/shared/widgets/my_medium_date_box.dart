import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum DateBoxState { done, today, notDone }

class MyMediumDateBox extends StatelessWidget {
  const MyMediumDateBox({
    super.key,
    required this.weekDay,
    required this.date,
    required this.state,
  });

  final String weekDay;
  final int date;
  final DateBoxState state;

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color textColor;

    switch (state) {
      case DateBoxState.done:
        background = AppColors.success;
        textColor = AppColors.textMuted;
      case DateBoxState.today:
        background = AppColors.primarySoft;
        textColor = Colors.white;
      case DateBoxState.notDone:
        background = AppColors.disabledBg;
        textColor = AppColors.textDisabled;
    }

    return Container(
      width: 50,
      height: 70,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(3.0),
            child: Text(
              weekDay,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.7),
                fontSize: 14,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(3.0),
            child: Text(
              date.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: state == DateBoxState.today
                    ? Colors.white
                    : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
