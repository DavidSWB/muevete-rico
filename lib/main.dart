import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // `Firebase.initializeApp()` sin opciones usa la configuración nativa
  // (`google-services.json` en Android, `GoogleService-Info.plist` en iOS).
  // Cuando se ejecute `flutterfire configure`, mover a:
  //   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: MueveteRicoApp()));
}
