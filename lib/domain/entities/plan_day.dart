/// Domain entity for a day in the plan template.
import 'exercise_ref.dart';

class PlanDay {
  const PlanDay({
    required this.day,
    required this.name,
    required this.exercises,
  });

  final int day;
  final Map<String, String> name;
  final List<ExerciseRef> exercises;

  factory PlanDay.fromJson(Map<String, dynamic> json) {
    return PlanDay(
      day: json['day'] as int,
      name: Map<String, String>.from(json['name'] as Map),
      exercises: (json['exercises'] as List)
          .map((e) => ExerciseRef.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}