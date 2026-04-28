import '../entities/training_session.dart';

/// HU-4 CA-2: detecta inactividad >= 7 días desde la última sesión.
/// Es lógica pura del dominio, sin dependencias del framework.
class CheckInactivity {
  const CheckInactivity({this.thresholdDays = 7});
  final int thresholdDays;

  bool call(List<TrainingSession> history, {DateTime? now}) {
    if (history.isEmpty) return true;
    final clock = now ?? DateTime.now();
    final last = history
        .map((s) => s.completedAt)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    return clock.difference(last).inDays >= thresholdDays;
  }
}
