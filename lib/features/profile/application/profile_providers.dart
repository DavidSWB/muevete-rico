import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_providers.dart';
import '../domain/entities/user_profile.dart';
import '../domain/repositories/profile_repository.dart';
import '../domain/usecases/create_profile.dart';
import '../domain/usecases/update_profile.dart';
import '../infrastructure/firebase_profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FirebaseProfileRepository(),
);

/// Use cases que SÍ tienen lógica (validación). Los lectores se hacen
/// directo al repo desde el stream provider de abajo.
final createProfileProvider = Provider<CreateProfile>(
  (ref) => CreateProfile(ref.watch(profileRepositoryProvider)),
);

final updateProfileProvider = Provider<UpdateProfile>(
  (ref) => UpdateProfile(ref.watch(profileRepositoryProvider)),
);

/// Stream del perfil del usuario autenticado actual.
/// Fuente de verdad para el AuthGate (decide login/onboarding/home).
final currentProfileProvider = StreamProvider<UserProfile?>((ref) {
  final auth = ref.watch(authStateProvider).valueOrNull;
  if (auth == null) return Stream.value(null);
  return ref.watch(profileRepositoryProvider).watchProfile(auth.uid);
});
