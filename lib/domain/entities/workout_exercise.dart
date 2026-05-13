import 'workout_set.dart';

/// Domain entity for an exercise inside a workout session.
class WorkoutExercise {
  const WorkoutExercise({
    required this.exerciseId,
    required this.variantId,
    required this.sets,
    required this.prescribedSets,
    required this.prescribedReps,
    this.prescribedDuration,
    this.requiredLevel = 'beginner',
    this.targets = const [],
  });

  final String exerciseId;
  final String variantId;
  final List<WorkoutSet> sets;
  final int prescribedSets;
  final int prescribedReps;
  final int? prescribedDuration;
  final String requiredLevel;
  final List<String> targets;

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'variantId': variantId,
      'sets': sets.map((s) => s.toMap()).toList(),
      'prescribedSets': prescribedSets,
      'prescribedReps': prescribedReps,
      'prescribedDuration': prescribedDuration,
      'requiredLevel': requiredLevel,
      'targets': targets,
    };
  }

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutExercise(
      exerciseId: _safeString(json['exerciseId']),
      variantId: _safeString(json['variantId']),
      sets: _parseSets(json['sets']),
      prescribedSets: _safeInt(json['prescribedSets']) ?? 3,
      prescribedReps: _safeInt(json['prescribedReps']) ?? 10,
      prescribedDuration: _safeInt(json['prescribedDuration']),
      requiredLevel: _safeString(json['requiredLevel']).isNotEmpty
          ? _safeString(json['requiredLevel'])
          : 'beginner',
      targets: _parseTargets(json['targets']),
    );
  }

  static List<WorkoutSet> _parseSets(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(WorkoutSet.fromJson)
        .toList();
  }

  static List<String> _parseTargets(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<String>().toList();
  }

  static String _safeString(dynamic value) {
    if (value is String) return value;
    if (value == null) return '';
    return value.toString();
  }

  static int? _safeInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
