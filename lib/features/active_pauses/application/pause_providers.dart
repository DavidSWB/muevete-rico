import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/pause_settings.dart';
import '../domain/repositories/pause_settings_repository.dart';
import '../domain/usecases/update_pause_settings.dart';
import '../infrastructure/local_pause_notification_service.dart';
import '../infrastructure/local_pause_settings_repository.dart';

final pauseSettingsRepositoryProvider =
    Provider<PauseSettingsRepository>((ref) => LocalPauseSettingsRepository());

final pauseNotifierProvider = Provider<PauseNotificationService>((ref) {
  final svc = LocalPauseNotificationService();
  svc.initialize();
  return svc;
});

final updatePauseSettingsProvider = Provider<UpdatePauseSettings>((ref) {
  return UpdatePauseSettings(
    repo: ref.watch(pauseSettingsRepositoryProvider),
    notifier: ref.watch(pauseNotifierProvider),
  );
});

final pauseSettingsProvider =
    FutureProvider<PauseSettings>((ref) async {
  return ref.watch(pauseSettingsRepositoryProvider).load();
});
