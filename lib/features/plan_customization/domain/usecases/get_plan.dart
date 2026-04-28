import '../entities/training_plan.dart';
import '../repositories/training_plan_repository.dart';

class GetPlan {
  GetPlan(this.repo);
  final TrainingPlanRepository repo;

  Future<TrainingPlan?> call(String uid) => repo.getPlan(uid);
}
