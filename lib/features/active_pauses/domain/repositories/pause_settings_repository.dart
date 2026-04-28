import '../entities/pause_settings.dart';

abstract class PauseSettingsRepository {
  Future<PauseSettings> load();
  Future<void> save(PauseSettings settings);
}

abstract class PauseNotificationService {
  Future<void> initialize();
  Future<void> schedulePeriodic(PauseSettings settings);
  Future<void> cancelAll();
  Future<void> showNow({required String title, required String body});
}
