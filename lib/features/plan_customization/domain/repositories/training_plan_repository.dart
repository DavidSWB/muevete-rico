import '../entities/training_plan.dart';

abstract class TrainingPlanRepository {
  Future<TrainingPlan?> getPlan(String uid);
  Future<void> savePlan(TrainingPlan plan);
  Stream<TrainingPlan?> watchPlan(String uid);
}
