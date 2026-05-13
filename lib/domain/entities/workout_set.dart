/// Domain entity for an individual set inside a workout exercise.
class WorkoutSet {
  const WorkoutSet({
    required this.reps,
    required this.completed,
  });

  final int reps;
  final bool completed;

  Map<String, dynamic> toMap() {
    return {
      'reps': reps,
      'completed': completed,
    };
  }

  factory WorkoutSet.fromJson(Map<String, dynamic> json) {
    return WorkoutSet(
      reps: _safeInt(json['reps']),
      completed: json['completed'] == true,
    );
  }

  static int _safeInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
