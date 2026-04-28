import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'features/auth/presentation/widgets/auth_wrapper.dart';

class MueveteRicoApp extends StatelessWidget {
  const MueveteRicoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Muévete Rico',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.black87),
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}
