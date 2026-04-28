import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entities/daily_routine.dart';
import '../domain/entities/exercise.dart';
import '../domain/repositories/training_repository.dart';

class FirebaseTrainingRepository implements TrainingRepository {
  FirebaseTrainingRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<DailyRoutine?> getRoutineFor({
    required String level,
    required String focus,
  }) async {
    final q = await _db
        .collection('rutinas')
        .where('level', isEqualTo: level)
        .where('focus', isEqualTo: focus)
        .limit(1)
        .get();
    if (q.docs.isEmpty) return _fallbackFor(level: level, focus: focus);
    final d = q.docs.first;
    final data = d.data();
    final exercises = ((data['exercises'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .map(_exerciseFromMap)
        .toList();
    return DailyRoutine(
      id: d.id,
      title: (data['title'] ?? 'Rutina') as String,
      level: level,
      focus: focus,
      exercises: exercises,
    );
  }

  Exercise _exerciseFromMap(Map<String, dynamic> m) => Exercise(
        id: (m['id'] ?? '') as String,
        name: (m['name'] ?? '') as String,
        description: (m['description'] ?? '') as String,
        durationSeconds: (m['durationSeconds'] ?? 30) as int,
        imageUrl: (m['imageUrl'] ?? '') as String,
      );

  /// Fallback local para que el MVP funcione aunque Firestore esté vacío.
  DailyRoutine _fallbackFor({required String level, required String focus}) {
    final base = <Exercise>[
      const Exercise(
        id: 'jumping-jacks',
        name: 'Jumping jacks',
        description: 'Saltos abriendo y cerrando piernas y brazos.',
        durationSeconds: 30,
        imageUrl: '',
      ),
      const Exercise(
        id: 'sentadillas',
        name: 'Sentadillas',
        description: 'Pies al ancho de hombros, baja controlado.',
        durationSeconds: 45,
        imageUrl: '',
      ),
      const Exercise(
        id: 'plancha',
        name: 'Plancha',
        description: 'Antebrazos en el piso, cuerpo recto.',
        durationSeconds: 30,
        imageUrl: '',
      ),
      const Exercise(
        id: 'estiramiento',
        name: 'Estiramiento',
        description: 'Estiramiento general de cierre.',
        durationSeconds: 60,
        imageUrl: '',
      ),
    ];
    return DailyRoutine(
      id: 'fallback-$level-$focus',
      title: 'Rutina ${focus[0].toUpperCase()}${focus.substring(1)}',
      level: level,
      focus: focus,
      exercises: base,
    );
  }
}
