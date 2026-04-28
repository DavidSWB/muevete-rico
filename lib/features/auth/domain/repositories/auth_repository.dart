import '../entities/auth_user.dart';

/// Port. La capa de dominio define el contrato; los adapters lo implementan.
abstract class AuthRepository {
  Stream<AuthUser?> authStateChanges();
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });
  Future<AuthUser> signUpWithEmail({
    required String email,
    required String password,
  });
  Future<void> signOut();
  Future<void> deleteAccount();
}
