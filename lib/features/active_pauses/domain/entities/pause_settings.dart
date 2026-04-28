/// Configuración de recordatorios de pausas activas.
class PauseSettings {
  const PauseSettings({
    required this.enabled,
    required this.intervalMinutes,
    required this.workStartHour,
    required this.workEndHour,
    required this.silentWeekends,
    required this.consecutiveIgnored,
  });

  final bool enabled;
  final int intervalMinutes; // tiempo de inactividad antes de recordar
  final int workStartHour;
  final int workEndHour;
  final bool silentWeekends;
  final int consecutiveIgnored;

  static const defaults = PauseSettings(
    enabled: true,
    intervalMinutes: 60,
    workStartHour: 9,
    workEndHour: 18,
    silentWeekends: true,
    consecutiveIgnored: 0,
  );

  PauseSettings copyWith({
    bool? enabled,
    int? intervalMinutes,
    int? workStartHour,
    int? workEndHour,
    bool? silentWeekends,
    int? consecutiveIgnored,
  }) {
    return PauseSettings(
      enabled: enabled ?? this.enabled,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      workStartHour: workStartHour ?? this.workStartHour,
      workEndHour: workEndHour ?? this.workEndHour,
      silentWeekends: silentWeekends ?? this.silentWeekends,
      consecutiveIgnored: consecutiveIgnored ?? this.consecutiveIgnored,
    );
  }

  /// HU-5 CA-1/3/4: criterio puro para decidir si toca enviar recordatorio.
  bool shouldNotifyAt(DateTime now) {
    if (!enabled) return false;
    if (silentWeekends && (now.weekday == DateTime.saturday ||
        now.weekday == DateTime.sunday)) {
      return false;
    }
    final h = now.hour;
    if (h < workStartHour || h >= workEndHour) return false;
    return true;
  }

  /// HU-5 CA-5: si el usuario ignora >=3 avisos seguidos, espaciar.
  Duration get effectiveInterval {
    if (consecutiveIgnored >= 3) {
      return Duration(minutes: intervalMinutes * 2);
    }
    return Duration(minutes: intervalMinutes);
  }
}
