import 'workout_exercise.dart';

/// Domain entity for WorkoutSession, representing a completed workout session.
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.userId,
    required this.date,
    required this.exercises,
    required this.durationSeconds,
    required this.planId,
    required this.day,
    required this.week,
    required this.completedReps,
    required this.completedSets,
    required this.adherence,
  });

  final String id;
  final String userId;
  final DateTime date;
  final List<WorkoutExercise> exercises;
  final int durationSeconds;
  final String planId;
  final int day;
  final int week;
  final int completedReps;
  final int completedSets;
  final double adherence;

  int get totalReps => completedReps;

  int get totalSets => completedSets;

  double get adherencePercentage => adherence;

  WorkoutSession copyWith({
    String? id,
    String? userId,
    DateTime? date,
    List<WorkoutExercise>? exercises,
    int? durationSeconds,
    String? planId,
    int? day,
    int? week,
    int? completedReps,
    int? completedSets,
    double? adherence,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      exercises: exercises ?? this.exercises,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      planId: planId ?? this.planId,
      day: day ?? this.day,
      week: week ?? this.week,
      completedReps: completedReps ?? this.completedReps,
      completedSets: completedSets ?? this.completedSets,
      adherence: adherence ?? this.adherence,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'date': date.toIso8601String(),
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'durationSeconds': durationSeconds,
      'planId': planId,
      'day': day,
      'week': week,
      'completedReps': completedReps,
      'completedSets': completedSets,
      'adherence': adherence,
    };
  }

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    return WorkoutSession(
      id: _safeString(json['id']),
      userId: _safeString(json['userId']),
      date: DateTime.parse(_safeString(json['date'])),
      exercises: _parseExercises(json['exercises']),
      durationSeconds: _safeInt(json['durationSeconds']) ?? 0,
      planId: _safeString(json['planId']),
      day: _safeInt(json['day']) ?? 1,
      week: _safeInt(json['week']) ?? 1,
      completedReps: _safeInt(json['completedReps']) ?? 0,
      completedSets: _safeInt(json['completedSets']) ?? 0,
      adherence: _safeDouble(json['adherence']) ?? 0.0,
    );
  }

  static List<WorkoutExercise> _parseExercises(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(WorkoutExercise.fromJson)
        .toList();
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

  static double? _safeDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}