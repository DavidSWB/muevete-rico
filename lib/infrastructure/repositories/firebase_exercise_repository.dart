import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';

class FirebaseExerciseRepository implements ExerciseRepository {
  FirebaseExerciseRepository([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<Exercise?> getExercise(String id) async {
    final doc = await _firestore.collection('exercises').doc(id).get();
    if (!doc.exists) return null;
    return Exercise.fromJson(doc.data() ?? const {});
  }

  @override
  Future<List<Exercise>> getExercises(List<String> ids) async {
    final validIds = ids.where((id) => id.isNotEmpty).toList();
    if (validIds.isEmpty) return const [];

    final List<Exercise> exercises = [];
    try {
      // Firestore whereIn is limited to 10 values, so batch the requests
      for (int i = 0; i < validIds.length; i += 10) {
        final batch = validIds.sublist(i, i + 10 > validIds.length ? validIds.length : i + 10);
        final snapshots = await _firestore
            .collection('exercises')
            .where(FieldPath.documentId, whereIn: batch)
            .get();
        exercises.addAll(snapshots.docs.map((d) => Exercise.fromJson(d.data())));
      }
    } catch (e) {
      // If batch query fails, try individual gets as fallback
      for (final id in validIds) {
        final exercise = await getExercise(id);
        if (exercise != null) exercises.add(exercise);
      }
    }
    return exercises;
  }
}
