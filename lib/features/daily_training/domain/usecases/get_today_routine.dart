import '../entities/daily_routine.dart';
import '../repositories/training_repository.dart';

class GetTodayRoutine {
  GetTodayRoutine(this.repo);
  final TrainingRepository repo;

  Future<DailyRoutine?> call({
    required String level,
    required String focus,
  }) {
    return repo.getRoutineFor(level: level, focus: focus);
  }
}
