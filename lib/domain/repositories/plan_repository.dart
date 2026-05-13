import '../entities/plan.dart';

abstract class PlanRepository {
  Future<Plan?> getPlan(String planId);
  Future<List<Plan>> getAllPlans();
}