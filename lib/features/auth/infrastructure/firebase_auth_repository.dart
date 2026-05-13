import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../../core/error/exceptions.dart';
import '../domain/entities/auth_user.dart';
import '../domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository([fb.FirebaseAuth? auth])
      : _auth = auth ?? fb.FirebaseAuth.instance;

  final fb.FirebaseAuth _auth;

  AuthUser? _toEntity(fb.User? u) =>
      u == null ? null : AuthUser(uid: u.uid, email: u.email ?? '');

  @override
  Stream<AuthUser?> authStateChanges() =>
      _auth.authStateChanges().map(_toEntity);

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = _toEntity(cred.user);
      if (user == null) throw AuthException('null-user', 'Usuario nulo.');
      return user;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(e.code, _translate(e.code));
    }
  }

  @override
  Future<AuthUser> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = _toEntity(cred.user);
      if (user == null) throw AuthException('null-user', 'Usuario nulo.');
      return user;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(e.code, _translate(e.code));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await user.delete();
  }

  String _translate(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No existe usuario con ese correo.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Credenciales inválidas.';
      case 'invalid-email':
        return 'Correo no válido.';
      case 'email-already-in-use':
        return 'El correo ya está registrado.';
      case 'weak-password':
        return 'La contraseña es demasiado débil.';
      default:
        return 'Error de autenticación.';
    }
  }
}
