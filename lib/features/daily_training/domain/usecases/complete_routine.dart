import '../../../progress/domain/entities/training_session.dart';
import '../../../progress/domain/repositories/progress_repository.dart';
import '../entities/daily_routine.dart';

/// HU-13: al terminar una rutina, registrar sesión en el historial.
class CompleteRoutine {
  CompleteRoutine(this.progress);
  final ProgressRepository progress;

  Future<void> call({
    required String uid,
    required DailyRoutine routine,
    required Duration actualDuration,
    String? notes,
  }) async {
    final session = TrainingSession(
      id: '${routine.id}-${DateTime.now().millisecondsSinceEpoch}',
      routineId: routine.id,
      completedAt: DateTime.now(),
      durationMinutes: actualDuration.inMinutes,
      notes: notes,
    );
    await progress.logSession(uid, session);
  }
}
