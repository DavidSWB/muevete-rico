import '../../../../domain/entities/workout_session.dart';
import '../../../../domain/repositories/workout_repository.dart';
import '../../../profile/domain/repositories/profile_repository.dart';

/// HU-8 CA-2 + HU-4 CA-1: registra la sesión completada.
///
/// - Persiste la sesión en `users/{uid}/workout_sessions` (y dentro de la
///   misma transacción, el WorkoutRepository actualiza `weekly_stats`).
/// - Suma 1 a `progressSummary.totalSessions`.
/// - Avanza `training.currentWeek` si esta sesión cae en una semana posterior
///   a la registrada (para que `GetDailyTraining` muestre el progreso).
/// - Si era la primera sesión del plan, fija `training.planStartDate` a hoy.
class CompleteWorkoutUseCase {
  CompleteWorkoutUseCase(this._workouts, this._profiles);

  final WorkoutRepository _workouts;
  final ProfileRepository _profiles;

  Future<void> call(WorkoutSession session) async {
    await _workouts.saveWorkoutSession(session);

    final profile = await _profiles.getProfile(session.userId);
    if (profile == null) return;

    final planStart = profile.planStartDate ?? session.date;
    final weekFromStart = (session.date.difference(planStart).inDays ~/ 7) + 1;
    final nextWeek = weekFromStart > (profile.currentWeek ?? 1)
        ? weekFromStart
        : profile.currentWeek;

    await _profiles.updateProfile(
      profile.copyWith(
        planStartDate: planStart,
        currentWeek: nextWeek,
        totalSessions: profile.totalSessions + 1,
      ),
    );
  }
}
