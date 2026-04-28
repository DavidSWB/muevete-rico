import '../entities/daily_routine.dart';

abstract class TrainingRepository {
  /// HU-8: rutina del día acorde a nivel + enfoque.
  Future<DailyRoutine?> getRoutineFor({
    required String level,
    required String focus,
  });
}
