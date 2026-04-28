/// Excepciones de adapters (infrastructure). Se traducen a [Failure] al
/// cruzar la frontera al dominio.
class ServerException implements Exception {
  ServerException(this.message);
  final String message;
}

class CacheException implements Exception {
  CacheException(this.message);
  final String message;
}

class AuthException implements Exception {
  AuthException(this.code, this.message);
  final String code;
  final String message;
}
