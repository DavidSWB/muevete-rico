/// Entidad de dominio para un usuario autenticado. Sin dependencias de Firebase.
class AuthUser {
  const AuthUser({required this.uid, required this.email});
  final String uid;
  final String email;
}
