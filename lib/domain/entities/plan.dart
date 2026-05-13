/// Domain entity for Plan, aligned with Firestore 'plans' collection.
import 'plan_day.dart';

class Plan {
  const Plan({
    required this.planId,
    required this.name,
    required this.daysPerWeek,
    required this.description,
    required this.template,
  });

  final String planId;
  final Map<String, String> name;
  final int daysPerWeek;
  final Map<String, String> description;
  final List<PlanDay> template;

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      planId: json['planId'] as String,
      name: Map<String, String>.from(json['name'] as Map),
      daysPerWeek: json['daysPerWeek'] as int,
      description: Map<String, String>.from(json['description'] as Map),
      template: (json['template'] as List)
          .map((d) => PlanDay.fromJson(d as Map<String, dynamic>))
          .toList(),
    );
  }
}