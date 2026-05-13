import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/exercise_ref.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/plan_day.dart';
import '../../domain/repositories/plan_repository.dart';

class FirebasePlanRepository implements PlanRepository {
  FirebasePlanRepository([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<Plan?> getPlan(String planId) async {
    final doc = await _firestore.collection('plans').doc(planId).get();
    if (!doc.exists) return null;
    return _parsePlan(doc.data() ?? const {});
  }

  @override
  Future<List<Plan>> getAllPlans() async {
    final snapshot = await _firestore.collection('plans').get();
    return snapshot.docs.map((d) => _parsePlan(d.data())).toList();
  }

  Plan _parsePlan(Map<String, dynamic> data) {
    return Plan(
      planId: _str(data['planId']),
      name: _strMap(data['name']),
      daysPerWeek: _int(data['daysPerWeek']),
      description: _strMap(data['description']),
      template: _parseTemplate(data['template']),
    );
  }

  List<PlanDay> _parseTemplate(dynamic data) {
    if (data is! List) return const [];
    return data.whereType<Map>().map((raw) {
      final m = raw.cast<String, dynamic>();
      return PlanDay(
        day: _int(m['day']),
        name: _strMap(m['name']),
        exercises: _parseExercises(m['exercises']),
      );
    }).toList();
  }

  List<ExerciseRef> _parseExercises(dynamic data) {
    if (data is! List) return const [];
    return data.whereType<Map>().map((raw) {
      final m = raw.cast<String, dynamic>();
      return ExerciseRef(
        exerciseId: _str(m['exerciseId']),
        type: _str(m['type']),
      );
    }).toList();
  }

  String _str(dynamic v) => v is String ? v : (v?.toString() ?? '');
  int _int(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  Map<String, String> _strMap(dynamic v) {
    if (v is! Map) return const {};
    return Map<String, String>.from(
      v.map((k, val) => MapEntry(k.toString(), val is String ? val : val.toString())),
    );
  }
}
