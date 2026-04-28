import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// HU-12: validar credenciales y abrir sesión.
class SignInWithEmail {
  SignInWithEmail(this._repo);
  final AuthRepository _repo;

  Future<Result<AuthUser>> call({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return const Err(
        ValidationFailure('Completa todos los campos obligatorios.'),
      );
    }
    if (!_emailValid(email)) {
      return const Err(ValidationFailure('Correo no válido.'));
    }
    try {
      final user = await _repo.signInWithEmail(
        email: email.trim(),
        password: password,
      );
      return Success(user);
    } on Exception catch (e) {
      return Err(AuthFailure(e.toString()));
    }
  }

  static bool _emailValid(String e) =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(e);
}
