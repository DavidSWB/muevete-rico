import 'exercise.dart';

/// HU-8: rutina del día. Compuesta por bloques de ejercicios.
class DailyRoutine {
  const DailyRoutine({
    required this.id,
    required this.title,
    required this.level,
    required this.focus,
    required this.exercises,
  });

  final String id;
  final String title;
  final String level; // basico | intermedio | avanzado
  final String focus; // cardio | fuerza | movilidad | mixto
  final List<Exercise> exercises;

  Duration get totalDuration => Duration(
        seconds: exercises.fold<int>(0, (a, e) => a + e.durationSeconds),
      );
}
