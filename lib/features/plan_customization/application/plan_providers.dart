import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_providers.dart';
import '../domain/entities/training_plan.dart';
import '../domain/repositories/training_plan_repository.dart';
import '../domain/usecases/customize_plan.dart';
import '../infrastructure/firebase_training_plan_repository.dart';

final trainingPlanRepositoryProvider = Provider<TrainingPlanRepository>(
  (ref) => FirebaseTrainingPlanRepository(),
);

/// HU-17: única use case con lógica (validación de rangos). Las lecturas
/// son directas via `currentPlanProvider`.
final customizePlanProvider = Provider<CustomizePlan>(
  (ref) => CustomizePlan(ref.watch(trainingPlanRepositoryProvider)),
);

/// Stream del plan personalizado actual del usuario (TrainingPlan).
/// Distinto al `Plan` de Firestore que viene de la colección `plans/`.
final currentPlanProvider = StreamProvider<TrainingPlan?>((ref) {
  final auth = ref.watch(authStateProvider).valueOrNull;
  if (auth == null) return Stream.value(null);
  return ref.watch(trainingPlanRepositoryProvider).watchPlan(auth.uid);
});
