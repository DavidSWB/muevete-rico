import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// HU-1 (paso 1): crear cuenta de autenticación. La creación del perfil
/// físico vive en `features/profile/.../create_profile.dart` y se invoca
/// después.
class SignUpWithEmail {
  SignUpWithEmail(this._repo);
  final AuthRepository _repo;

  Future<Result<AuthUser>> call({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (username.trim().isEmpty ||
        email.trim().isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      return const Err(ValidationFailure('Todos los campos son obligatorios.'));
    }
    if (password != confirmPassword) {
      return const Err(ValidationFailure('Las contraseñas no coinciden.'));
    }
    if (password.length < 6) {
      return const Err(
        ValidationFailure('La contraseña debe tener al menos 6 caracteres.'),
      );
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      return const Err(ValidationFailure('Correo electrónico no válido.'));
    }
    try {
      final user = await _repo.signUpWithEmail(
        email: email.trim(),
        password: password,
      );
      return Success(user);
    } on Exception catch (e) {
      return Err(AuthFailure(e.toString()));
    }
  }
}
