import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/weekly_stats.dart';
import '../../../domain/entities/workout_session.dart';
import '../../../domain/repositories/workout_repository.dart';
import '../../../infrastructure/repositories/firebase_workout_repository.dart';
import '../../auth/application/auth_providers.dart';

/// HU-4: progreso del usuario. Una sola fuente de verdad — `WorkoutRepository`
/// (subcolección `users/{uid}/workout_sessions`). `home_page` y `progress_page`
/// leen del mismo stream, así "refrescar tras workout" funciona automático.
final workoutRepositoryProvider = Provider<WorkoutRepository>(
  (ref) => FirebaseWorkoutRepository(),
);

final workoutHistoryProvider = StreamProvider<List<WorkoutSession>>((ref) {
  final auth = ref.watch(authStateProvider).valueOrNull;
  if (auth == null) return Stream.value(const []);
  return ref.watch(workoutRepositoryProvider).watchWorkoutHistory(auth.uid);
});

/// HU-13: ¿ya entrenó hoy? Se deriva del historial; no requiere un round-trip
/// extra a Firestore.
final hasTrainedTodayProvider = FutureProvider<bool>((ref) async {
  final sessions = await ref.watch(workoutHistoryProvider.future);
  final now = DateTime.now();
  return sessions.any((s) =>
      s.date.year == now.year &&
      s.date.month == now.month &&
      s.date.day == now.day);
});

final weeklyStatsProvider = StreamProvider<List<WeeklyStats>>((ref) {
  final auth = ref.watch(authStateProvider).valueOrNull;
  if (auth == null) return Stream.value(const []);
  return ref.watch(workoutRepositoryProvider).watchWeeklyStats(auth.uid);
});

/// HU-4 CA-2: bandera de inactividad (más de 7 días sin entrenar).
bool isInactive(List<WorkoutSession> sessions) {
  if (sessions.isEmpty) return false;
  return DateTime.now().difference(sessions.first.date).inDays >= 7;
}
