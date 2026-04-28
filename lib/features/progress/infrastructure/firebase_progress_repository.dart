import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entities/training_session.dart';
import '../domain/repositories/progress_repository.dart';

class FirebaseProgressRepository implements ProgressRepository {
  FirebaseProgressRepository([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _ref(String uid) {
    return _firestore.collection('usuarios').doc(uid).collection('sesiones');
  }

  TrainingSession _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    return TrainingSession(
      id: doc.id,
      routineId: d['routineId'] ?? '',
      completedAt: (d['completedAt'] as Timestamp).toDate(),
      durationMinutes: (d['durationMinutes'] ?? 0) as int,
      notes: d['notes'] as String?,
    );
  }

  @override
  Future<void> logSession(String uid, TrainingSession session) async {
    await _ref(uid).add({
      'routineId': session.routineId,
      'completedAt': Timestamp.fromDate(session.completedAt),
      'durationMinutes': session.durationMinutes,
      'notes': session.notes,
    });
  }

  @override
  Future<List<TrainingSession>> fetchHistory(
    String uid, {
    int limit = 60,
  }) async {
    final snap = await _ref(uid)
        .orderBy('completedAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map(_fromDoc).toList();
  }

  @override
  Stream<List<TrainingSession>> watchHistory(String uid) {
    return _ref(uid)
        .orderBy('completedAt', descending: true)
        .limit(60)
        .snapshots()
        .map((snap) => snap.docs.map(_fromDoc).toList());
  }
}
