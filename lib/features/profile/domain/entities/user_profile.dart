/// Perfil físico del usuario. Entidad pura del dominio.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.username,
    required this.email,
    required this.age,
    required this.sex,
    required this.weight,
    required this.height,
    required this.stats,
    required this.createdAt,
    this.medicalConditions,
  });

  final String uid;
  final String username;
  final String email;
  final int age;
  final String sex;
  final double weight;
  final double height;
  final Map<String, double> stats;
  final DateTime createdAt;
  final String? medicalConditions;

  /// IMC: peso(kg) / estatura(m)^2.
  double get bmi {
    if (height <= 0) return 0;
    final m = height / 100.0;
    return weight / (m * m);
  }

  /// HU-3: nivel global a partir de stats (1..5/6 → básico/intermedio/avanzado).
  String get level {
    if (stats.isEmpty) return 'sin_diagnostico';
    final avg =
        stats.values.fold<double>(0, (a, b) => a + b) / stats.length;
    if (avg < 2.5) return 'basico';
    if (avg < 4.0) return 'intermedio';
    return 'avanzado';
  }

  UserProfile copyWith({
    String? username,
    int? age,
    String? sex,
    double? weight,
    double? height,
    Map<String, double>? stats,
    String? medicalConditions,
  }) {
    return UserProfile(
      uid: uid,
      username: username ?? this.username,
      email: email,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      stats: stats ?? this.stats,
      createdAt: createdAt,
      medicalConditions: medicalConditions ?? this.medicalConditions,
    );
  }
}
