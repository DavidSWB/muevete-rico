// domain/repositories/workout_repository.dart
import '../entities/weekly_stats.dart';
import '../entities/workout_session.dart';

abstract class WorkoutRepository {
  Future<void> saveWorkoutSession(WorkoutSession session);
  Future<List<WorkoutSession>> getWorkoutHistory(String userId);
  Stream<List<WorkoutSession>> watchWorkoutHistory(String userId);
  Future<bool> hasTrainedToday(String userId);
  Stream<List<WeeklyStats>> watchWeeklyStats(String userId);
}