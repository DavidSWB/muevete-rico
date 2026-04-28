import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/entities/pause_settings.dart';
import '../domain/repositories/pause_settings_repository.dart';

class LocalPauseNotificationService implements PauseNotificationService {
  LocalPauseNotificationService([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  static const _channelId = 'active_pauses';
  static const _notifId = 1001;

  @override
  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
  }

  @override
  Future<void> schedulePeriodic(PauseSettings settings) async {
    await cancelAll();
    if (!settings.enabled) return;

    final mins = settings.effectiveInterval.inMinutes;
    final repeat = mins <= 15
        ? RepeatInterval.everyMinute
        : (mins <= 60 ? RepeatInterval.hourly : RepeatInterval.daily);

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        'Pausas activas',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.periodicallyShow(
      _notifId,
      'Hora de moverte',
      'Tómate una pausa activa breve.',
      repeat,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<void> showNow({required String title, required String body}) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        'Pausas activas',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(_notifId, title, body, details);
  }
}
