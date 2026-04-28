import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_providers.dart';
import '../../plan_customization/application/plan_providers.dart';
import '../../profile/application/profile_providers.dart';
import '../../progress/application/progress_providers.dart';
import '../domain/entities/daily_routine.dart';
import '../domain/repositories/training_repository.dart';
import '../domain/usecases/complete_routine.dart';
import '../domain/usecases/get_today_routine.dart';
import '../infrastructure/firebase_training_repository.dart';

final trainingRepositoryProvider = Provider<TrainingRepository>(
  (ref) => FirebaseTrainingRepository(),
);

final getTodayRoutineProvider = Provider<GetTodayRoutine>(
  (ref) => GetTodayRoutine(ref.watch(trainingRepositoryProvider)),
);

final completeRoutineProvider = Provider<CompleteRoutine>(
  (ref) => CompleteRoutine(ref.watch(progressRepositoryProvider)),
);

/// Combina perfil + plan para resolver la rutina de hoy.
final todayRoutineProvider = FutureProvider<DailyRoutine?>((ref) async {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  final plan = ref.watch(currentPlanProvider).valueOrNull;
  if (profile == null) return null;
  final level = profile.level == 'sin_diagnostico' ? 'basico' : profile.level;
  final focus = plan?.focus ?? 'mixto';
  return ref.watch(getTodayRoutineProvider).call(level: level, focus: focus);
});

/// HU-13: ¿hoy hay actividad? Si hay plan, depende del calendario; si no,
/// se ofrece la rutina recomendada igualmente.
final isTrainingDayProvider = Provider<bool>((ref) {
  final plan = ref.watch(currentPlanProvider).valueOrNull;
  if (plan == null) return true;
  return plan.isTrainingDay(DateTime.now());
});

final authUidProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).valueOrNull?.uid;
});
