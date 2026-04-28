/// Sesión de entrenamiento registrada por el usuario.
class TrainingSession {
  const TrainingSession({
    required this.id,
    required this.routineId,
    required this.completedAt,
    required this.durationMinutes,
    this.notes,
  });

  final String id;
  final String routineId;
  final DateTime completedAt;
  final int durationMinutes;
  final String? notes;
}
