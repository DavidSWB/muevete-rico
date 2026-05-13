import '../../../../domain/entities/workout_exercise.dart';
import '../../../../domain/entities/workout_set.dart';

class DailyTraining {
  const DailyTraining({
    required this.planId,
    required this.day,
    required this.week,
    required this.name,
    required this.exercises,
  });

  final String planId;
  final int day;
  final int week;
  final Map<String, String> name;
  final List<DailyTrainingExercise> exercises;
}

class DailyTrainingExercise {
  const DailyTrainingExercise({
    required this.exerciseId,
    required this.variantId,
    required this.requiredLevel,
    required this.targets,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.type,
    required this.sets,
    required this.reps,
    this.duration,
  });

  final String exerciseId;
  final String variantId;
  final String requiredLevel;
  final List<String> targets;
  final Map<String, String> name;
  final Map<String, String> description;
  final String imageUrl;
  final String type;
  final int sets;
  final int reps;
  final int? duration;

  WorkoutExercise toWorkoutExercise({bool completed = false}) {
    return WorkoutExercise(
      exerciseId: exerciseId,
      variantId: variantId,
      sets: List.generate(
        sets,
        (index) => WorkoutSet(reps: reps, completed: completed),
      ),
      prescribedSets: sets,
      prescribedReps: reps,
      prescribedDuration: duration,
      requiredLevel: requiredLevel,
      targets: targets,
    );
  }
}
