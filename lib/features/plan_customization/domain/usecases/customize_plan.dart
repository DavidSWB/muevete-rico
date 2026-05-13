import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/training_plan.dart';
import '../repositories/training_plan_repository.dart';

/// HU-17 CA-1/2: valida y persiste el plan personalizado.
class CustomizePlan {
  CustomizePlan(this.repo);
  final TrainingPlanRepository repo;

  Future<Result<TrainingPlan>> call(TrainingPlan plan) async {
    if (plan.daysPerWeek < 2 || plan.daysPerWeek > 3) {
      return const Err(ValidationFailure('Solo se permiten 2 o 3 días por semana'));
    }
    if (plan.weekdays.length != plan.daysPerWeek) {
      return const Err(ValidationFailure(
          'Selecciona exactamente la cantidad de días indicada'));
    }
    if (plan.minutesPerSession < 10 || plan.minutesPerSession > 120) {
      return const Err(
          ValidationFailure('Duración por sesión fuera de rango (10-120 min)'));
    }
    const validFocus = {'cardio', 'fuerza', 'movilidad', 'mixto'};
    if (!validFocus.contains(plan.focus)) {
      return const Err(ValidationFailure('Enfoque inválido'));
    }
    try {
      final next = plan.copyWith(updatedAt: DateTime.now());
      await repo.savePlan(next);
      return Success(next);
    } catch (e) {
      return Err(UnknownFailure(e.toString()));
    }
  }
}
