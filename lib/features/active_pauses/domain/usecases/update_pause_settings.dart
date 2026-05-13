import '../entities/pause_settings.dart';
import '../repositories/pause_settings_repository.dart';

/// HU-5 CA-1/2: aplica nueva configuración. Si está activo, reprograma
/// el scheduler local; si no, lo cancela.
class UpdatePauseSettings {
  UpdatePauseSettings({required this.repo, required this.notifier});
  final PauseSettingsRepository repo;
  final PauseNotificationService notifier;

  Future<void> call(PauseSettings next) async {
    await repo.save(next);
    if (next.enabled) {
      await notifier.schedulePeriodic(next);
    } else {
      await notifier.cancelAll();
    }
  }
}
