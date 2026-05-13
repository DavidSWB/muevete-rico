/// Domain entity for an exercise reference in a plan day.
class ExerciseRef {
  const ExerciseRef({
    required this.exerciseId,
    required this.type,
  });

  final String exerciseId;
  final String type;

  factory ExerciseRef.fromJson(Map<String, dynamic> json) {
    return ExerciseRef(
      exerciseId: json['exerciseId'] as String,
      type: json['type'] as String,
    );
  }
}