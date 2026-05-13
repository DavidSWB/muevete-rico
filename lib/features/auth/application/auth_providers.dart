import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/auth_user.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/sign_in_with_email.dart';
import '../domain/usecases/sign_up_with_email.dart';
import '../infrastructure/firebase_auth_repository.dart';

/// Composición raíz: el adapter concreto se inyecta acá. Cambiar de
/// proveedor (mock, REST, otro BaaS) implica reemplazar solo esta línea.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(),
);

final signInWithEmailProvider = Provider<SignInWithEmail>(
  (ref) => SignInWithEmail(ref.watch(authRepositoryProvider)),
);

final signUpWithEmailProvider = Provider<SignUpWithEmail>(
  (ref) => SignUpWithEmail(ref.watch(authRepositoryProvider)),
);

/// Cerrar sesión: sin validación, callable directo al repositorio.
final signOutProvider = Provider<Future<void> Function()>(
  (ref) => () => ref.read(authRepositoryProvider).signOut(),
);

final authStateProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);
