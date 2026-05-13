class ProgressionRuleStep {
  const ProgressionRuleStep({
    required this.week,
    required this.sets,
    required this.reps,
    this.duration,
  });

  final int week;
  final int sets;
  final int reps;
  final int? duration;

  factory ProgressionRuleStep.fromJson(Map<String, dynamic> json) {
    return ProgressionRuleStep(
      week: _safeInt(json['week']),
      sets: _safeInt(json['sets']),
      reps: _safeInt(json['reps']),
      duration: _safeInt(json['duration']) > 0 ? _safeInt(json['duration']) : null,
    );
  }

  static int _safeInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class ProgressionRule {
  const ProgressionRule({
    required this.id,
    required this.type,
    required this.level,
    required this.cycle,
    required this.reset,
  });

  final String id;
  final String type;
  final String level;
  final List<ProgressionRuleStep> cycle;
  final bool reset;

  factory ProgressionRule.fromJson(Map<String, dynamic> json) {
    return ProgressionRule(
      id: _safeString(json['id']),
      type: _safeString(json['type']),
      level: _safeString(json['level']),
      cycle: _parseCycle(json['cycle']),
      reset: json['reset'] == true,
    );
  }

  ProgressionRuleStep? stepForWeek(int week) {
    return cycle.firstWhere(
      (step) => step.week == week,
      orElse: () => cycle.isNotEmpty ? cycle.last : const ProgressionRuleStep(week: 1, sets: 3, reps: 10),
    );
  }

  static List<ProgressionRuleStep> _parseCycle(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ProgressionRuleStep.fromJson)
        .toList();
  }

  static String _safeString(dynamic value) {
    if (value is String) return value;
    if (value == null) return '';
    return value.toString();
  }
}
