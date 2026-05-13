/// Domain entity for weekly statistics.
class WeeklyStats {
  const WeeklyStats({
    required this.id,
    required this.weekStart,
    required this.sessions,
    required this.totalMinutes,
    required this.totalReps,
    required this.totalSets,
    required this.averageAdherence,
  });

  final String id;
  final DateTime weekStart;
  final int sessions;
  final int totalMinutes;
  final int totalReps;
  final int totalSets;
  final double averageAdherence;

  factory WeeklyStats.fromJson(Map<String, dynamic> json) {
    return WeeklyStats(
      id: _safeString(json['id']),
      weekStart: DateTime.parse(_safeString(json['weekStart'])),
      sessions: _safeInt(json['sessions']),
      totalMinutes: _safeInt(json['totalMinutes']),
      totalReps: _safeInt(json['totalReps']),
      totalSets: _safeInt(json['totalSets']),
      averageAdherence: _safeDouble(json['averageAdherence']),
    );
  }

  static String _safeString(dynamic value) {
    if (value is String) return value;
    if (value == null) return '';
    return value.toString();
  }

  static int _safeInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _safeDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}