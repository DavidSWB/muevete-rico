import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entities/diagnosis_result.dart';
import '../domain/entities/question.dart';
import '../domain/repositories/diagnosis_repository.dart';

class FirebaseDiagnosisRepository implements DiagnosisRepository {
  FirebaseDiagnosisRepository([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<Question>> fetchQuestions() async {
    final snap = await _firestore
        .collection('preguntas')
        .orderBy('order')
        .get();
    return snap.docs.map((doc) {
      final d = doc.data();
      return Question(
        id: doc.id,
        text: d['question'] ?? '',
        categories: List<String>.from(d['categories'] ?? const []),
        imagePath: d['imagePath'] ?? '',
        order: d['order'] ?? 0,
        options: (d['options'] as List? ?? [])
            .map((o) => QuestionOption(
                  text: o['text'] ?? '',
                  value: (o['value'] as num).toInt(),
                ))
            .toList(),
      );
    }).toList();
  }

  @override
  Future<void> saveResult(String uid, DiagnosisResult result) async {
    await _firestore
        .collection('usuarios')
        .doc(uid)
        .collection('diagnosticos')
        .add({
      'stats': result.stats,
      'takenAt': Timestamp.fromDate(result.takenAt),
      'level': result.level,
    });
  }

  DocumentReference<Map<String, dynamic>> _partialDoc(String uid) {
    return _firestore
        .collection('usuarios')
        .doc(uid)
        .collection('diagnostico_parcial')
        .doc('current');
  }

  @override
  Future<void> savePartialProgress(
    String uid,
    DiagnosisProgress progress,
  ) async {
    await _partialDoc(uid).set({
      'answers':
          progress.answers.map((k, v) => MapEntry(k.toString(), v)),
      'updatedAt': Timestamp.fromDate(progress.updatedAt),
    });
  }

  @override
  Future<DiagnosisProgress?> loadPartialProgress(String uid) async {
    final doc = await _partialDoc(uid).get();
    if (!doc.exists) return null;
    final d = doc.data()!;
    final raw = (d['answers'] as Map?) ?? {};
    final parsed = <int, int>{};
    raw.forEach((k, v) {
      final ki = int.tryParse(k.toString());
      if (ki != null) parsed[ki] = (v as num).toInt();
    });
    return DiagnosisProgress(
      answers: parsed,
      updatedAt: (d['updatedAt'] as Timestamp).toDate(),
    );
  }

  @override
  Future<void> clearPartialProgress(String uid) => _partialDoc(uid).delete();
}
