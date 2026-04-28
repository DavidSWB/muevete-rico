import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entities/training_plan.dart';
import '../domain/repositories/training_plan_repository.dart';

class FirebaseTrainingPlanRepository implements TrainingPlanRepository {
  FirebaseTrainingPlanRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('usuarios').doc(uid).collection('plan').doc('actual');

  @override
  Future<TrainingPlan?> getPlan(String uid) async {
    final snap = await _doc(uid).get();
    if (!snap.exists) return null;
    return _fromMap(uid, snap.data()!);
  }

  @override
  Future<void> savePlan(TrainingPlan plan) async {
    await _doc(plan.uid).set(plan.toMap());
  }

  @override
  Stream<TrainingPlan?> watchPlan(String uid) =>
      _doc(uid).snapshots().map((s) => s.exists ? _fromMap(uid, s.data()!) : null);

  TrainingPlan _fromMap(String uid, Map<String, dynamic> m) {
    final updatedRaw = m['updatedAt'];
    DateTime updated;
    if (updatedRaw is Timestamp) {
      updated = updatedRaw.toDate();
    } else if (updatedRaw is String) {
      updated = DateTime.tryParse(updatedRaw) ?? DateTime.now();
    } else {
      updated = DateTime.now();
    }
    return TrainingPlan(
      uid: uid,
      programId: (m['programId'] ?? '') as String,
      daysPerWeek: (m['daysPerWeek'] ?? 3) as int,
      weekdays: ((m['weekdays'] as List?) ?? const [1, 3, 5])
          .map((e) => e as int)
          .toList(),
      minutesPerSession: (m['minutesPerSession'] ?? 30) as int,
      focus: (m['focus'] ?? 'mixto') as String,
      updatedAt: updated,
    );
  }
}
