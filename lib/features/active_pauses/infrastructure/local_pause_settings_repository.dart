import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/pause_settings.dart';
import '../domain/repositories/pause_settings_repository.dart';

class LocalPauseSettingsRepository implements PauseSettingsRepository {
  static const _kEnabled = 'pause.enabled';
  static const _kInterval = 'pause.interval';
  static const _kStart = 'pause.workStart';
  static const _kEnd = 'pause.workEnd';
  static const _kSilent = 'pause.silentWeekends';
  static const _kIgnored = 'pause.consecutiveIgnored';

  @override
  Future<PauseSettings> load() async {
    final p = await SharedPreferences.getInstance();
    return PauseSettings(
      enabled: p.getBool(_kEnabled) ?? PauseSettings.defaults.enabled,
      intervalMinutes:
          p.getInt(_kInterval) ?? PauseSettings.defaults.intervalMinutes,
      workStartHour:
          p.getInt(_kStart) ?? PauseSettings.defaults.workStartHour,
      workEndHour: p.getInt(_kEnd) ?? PauseSettings.defaults.workEndHour,
      silentWeekends:
          p.getBool(_kSilent) ?? PauseSettings.defaults.silentWeekends,
      consecutiveIgnored: p.getInt(_kIgnored) ?? 0,
    );
  }

  @override
  Future<void> save(PauseSettings s) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kEnabled, s.enabled);
    await p.setInt(_kInterval, s.intervalMinutes);
    await p.setInt(_kStart, s.workStartHour);
    await p.setInt(_kEnd, s.workEndHour);
    await p.setBool(_kSilent, s.silentWeekends);
    await p.setInt(_kIgnored, s.consecutiveIgnored);
  }
}
