import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entities/program.dart';
import '../domain/repositories/program_repository.dart';

class FirebaseProgramRepository implements ProgramRepository {
  FirebaseProgramRepository([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<Program>> fetchProgramsForLevel(String level) async {
    final snap = await _firestore
        .collection('programas')
        .where('level', isEqualTo: level)
        .where('active', isEqualTo: true)
        .get();

    if (snap.docs.isEmpty) {
      return _fallback(level);
    }

    return snap.docs.map((doc) {
      final d = doc.data();
      return Program(
        id: doc.id,
        name: d['name'] ?? '',
        level: d['level'] ?? level,
        description: d['description'] ?? '',
        routineIds: List<String>.from(d['routineIds'] ?? const []),
      );
    }).toList();
  }

  /// Fallback local cuando Firestore aún no tiene programas semilla.
  /// Garantiza que la app es usable mientras se siembra el contenido.
  List<Program> _fallback(String level) {
    switch (level) {
      case 'basico':
        return const [
          Program(
            id: 'fallback-basic',
            name: 'Plan inicial de movilidad',
            level: 'basico',
            description:
                'Rutinas suaves de movilidad y fortalecimiento básico.',
            routineIds: [],
          ),
        ];
      case 'intermedio':
        return const [
          Program(
            id: 'fallback-intermediate',
            name: 'Fortalecimiento moderado',
            level: 'intermedio',
            description: 'Movilidad + fuerza corporal con progresiones.',
            routineIds: [],
          ),
        ];
      case 'avanzado':
        return const [
          Program(
            id: 'fallback-advanced',
            name: 'Plan avanzado',
            level: 'avanzado',
            description: 'Sesiones intensas con cargas progresivas.',
            routineIds: [],
          ),
        ];
      default:
        return const [];
    }
  }
}
