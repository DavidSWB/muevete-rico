/// Perfil del usuario. Entidad pura de dominio.
///
/// Representa el documento `users/{uid}` (ver `docs/colecciones`). En el
/// modelo dejamos los campos planos; el repositorio se encarga de mapearlos
/// hacia los submaps `training` y `progressSummary` que viven en Firestore.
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
    this.activePlanId,
    this.planStartDate,
    this.currentWeek,
    this.totalSessions = 0,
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

  /// Apuntan a `users/{uid}.training.*` (ver `colecciones_1.5.docx`).
  final String? activePlanId;
  final DateTime? planStartDate;
  final int? currentWeek;

  /// `users/{uid}.progressSummary.totalSessions`.
  final int totalSessions;

  /// IMC: peso(kg) / estatura(m)^2.
  double get bmi {
    if (height <= 0) return 0;
    final m = height / 100.0;
    return weight / (m * m);
  }

  /// HU-2/HU-3: ¿ya completó el diagnóstico? `stats` se inicializa con ceros
  /// al crear el perfil; al pasar el test, `SubmitDiagnosis` los reemplaza con
  /// los promedios (1..5/6 por categoría).
  bool get hasDiagnosis => stats.values.any((v) => v > 0);

  /// HU-17: ¿ya tiene plan generado tras la personalización?
  bool get hasPlan => (activePlanId ?? '').isNotEmpty;

  /// HU-3: nivel global. Solo válido si `hasDiagnosis == true`.
  String get level {
    if (!hasDiagnosis) return 'sin_diagnostico';
    final avg = stats.values.fold<double>(0, (a, b) => a + b) / stats.length;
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
    String? activePlanId,
    DateTime? planStartDate,
    int? currentWeek,
    int? totalSessions,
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
      activePlanId: activePlanId ?? this.activePlanId,
      planStartDate: planStartDate ?? this.planStartDate,
      currentWeek: currentWeek ?? this.currentWeek,
      totalSessions: totalSessions ?? this.totalSessions,
    );
  }
}
