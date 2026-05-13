import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/exercise.dart';
import '../../../domain/repositories/exercise_repository.dart';
import '../../../domain/repositories/plan_repository.dart';
import '../../../domain/repositories/progression_rule_repository.dart';
import '../../../domain/services/exercise_progression_service.dart';
import '../../../infrastructure/repositories/firebase_exercise_repository.dart';
import '../../../infrastructure/repositories/firebase_plan_repository.dart';
import '../../../infrastructure/repositories/firebase_progression_rule_repository.dart';
import '../../auth/application/auth_providers.dart';
import '../../profile/application/profile_providers.dart';
import '../../progress/application/progress_providers.dart';
import '../domain/entities/daily_training.dart';
import '../domain/usecases/complete_workout.dart';
import '../domain/usecases/get_today_workout.dart';

final planRepositoryProvider = Provider<PlanRepository>(
  (ref) => FirebasePlanRepository(),
);

final exerciseRepositoryProvider = Provider<ExerciseRepository>(
  (ref) => FirebaseExerciseRepository(),
);

final progressionRuleRepositoryProvider = Provider<ProgressionRuleRepository>(
  (ref) => FirebaseProgressionRuleRepository(),
);

final getTodayWorkoutUseCaseProvider = Provider<GetDailyTrainingUseCase>(
  (ref) => GetDailyTrainingUseCase(
    ref.watch(profileRepositoryProvider),
    ref.watch(planRepositoryProvider),
    ref.watch(exerciseRepositoryProvider),
    ref.watch(progressionRuleRepositoryProvider),
    const ExerciseProgressionService(),
  ),
);

final completeWorkoutProvider = Provider<CompleteWorkoutUseCase>(
  (ref) => CompleteWorkoutUseCase(
    ref.watch(workoutRepositoryProvider),
    ref.watch(profileRepositoryProvider),
  ),
);

/// UID del usuario autenticado o `null` si no hay sesión.
final authUidProvider = Provider<String?>(
  (ref) => ref.watch(authStateProvider).valueOrNull?.uid,
);

/// HU-8: entrenamiento de hoy. Se refresca cuando cambian `auth` o `profile`
/// — esto último importa porque al completar un workout se actualiza
/// `totalSessions` / `currentWeek` en el perfil y la home debe re-rendear.
final todayWorkoutProvider = FutureProvider<DailyTraining?>((ref) async {
  final uid = ref.watch(authUidProvider);
  if (uid == null) return null;
  // Observa el perfil para invalidar este provider cuando cambie.
  ref.watch(currentProfileProvider);
  return ref.read(getTodayWorkoutUseCaseProvider).call(uid);
});

final exercisesProvider =
    FutureProvider.family<List<Exercise>, List<String>>((ref, ids) {
  return ref.watch(exerciseRepositoryProvider).getExercises(ids);
});
