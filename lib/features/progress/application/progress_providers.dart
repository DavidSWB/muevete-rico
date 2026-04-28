import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_providers.dart';
import '../domain/entities/training_session.dart';
import '../domain/repositories/progress_repository.dart';
import '../domain/usecases/check_inactivity.dart';
import '../domain/usecases/get_history.dart';
import '../domain/usecases/log_session.dart';
import '../infrastructure/firebase_progress_repository.dart';

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => FirebaseProgressRepository(),
);

final logSessionProvider = Provider<LogSession>(
  (ref) => LogSession(ref.watch(progressRepositoryProvider)),
);

final getHistoryProvider = Provider<GetHistory>(
  (ref) => GetHistory(ref.watch(progressRepositoryProvider)),
);

final checkInactivityProvider = Provider<CheckInactivity>(
  (ref) => const CheckInactivity(),
);

final historyStreamProvider = StreamProvider<List<TrainingSession>>((ref) {
  final auth = ref.watch(authStateProvider).valueOrNull;
  if (auth == null) return Stream.value(const []);
  return ref.watch(getHistoryProvider).watch(auth.uid);
});
