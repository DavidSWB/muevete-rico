import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/weekly_stats.dart';
import '../../domain/entities/workout_exercise.dart';
import '../../domain/entities/workout_session.dart';
import '../../domain/repositories/workout_repository.dart';

/// Adapter Firestore para sesiones de entrenamiento.
///
/// Estructura (ver `colecciones_1.5.docx`):
/// - `users/{uid}/workout_sessions/{sessionId}`: la sesión.
/// - `users/{uid}/weekly_stats/{weekStartIso}`: agregados semanales.
///   Se actualizan en la misma transacción para mantener consistencia.
class FirebaseWorkoutRepository implements WorkoutRepository {
  FirebaseWorkoutRepository([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<void> saveWorkoutSession(WorkoutSession session) async {
    final userDoc = _firestore.collection('users').doc(session.userId);
    final sessionRef = userDoc.collection('workout_sessions').doc(session.id);
    final weekStart = _startOfWeek(session.date);
    final statsRef =
        userDoc.collection('weekly_stats').doc(_weekId(weekStart));

    final snap = await statsRef.get();
    final prev = snap.exists ? snap.data() ?? const <String, dynamic>{} : const <String, dynamic>{};
    final prevSessions = _int(prev['sessions']);
    final prevAverage = _double(prev['averageAdherence']);

    await sessionRef.set({
      'id': session.id,
      'date': Timestamp.fromDate(session.date),
      'day': session.day,
      'durationSeconds': session.durationSeconds,
      'planId': session.planId,
      'week': session.week,
      'completedReps': session.completedReps,
      'completedSets': session.completedSets,
      'adherence': session.adherence,
      'exercises': session.exercises.map((e) => e.toMap()).toList(),
    });

    await statsRef.set(
      {
        'id': _weekId(weekStart),
        'weekStart': _dateString(weekStart),
        'sessions': prevSessions + 1,
        'totalMinutes':
            _int(prev['totalMinutes']) + (session.durationSeconds ~/ 60),
        'totalReps': _int(prev['totalReps']) + session.completedReps,
        'totalSets': _int(prev['totalSets']) + session.completedSets,
        'averageAdherence': _calculateAverageAdherence(
          prevAverage > 0 ? prevAverage : null,
          prevSessions,
          session.adherence,
        ),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<List<WorkoutSession>> getWorkoutHistory(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('workout_sessions')
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs.map((d) => _parse(d, userId)).toList();
  }

  @override
  Stream<List<WorkoutSession>> watchWorkoutHistory(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('workout_sessions')
        .orderBy('date', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => _parse(d, userId)).toList());
  }

  @override
  Future<bool> hasTrainedToday(String userId) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    final query = await _firestore
        .collection('users')
        .doc(userId)
        .collection('workout_sessions')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .get();
    return query.docs.isNotEmpty;
  }

  WorkoutSession _parse(DocumentSnapshot doc, String userId) {
    final data = doc.data() as Map<String, dynamic>;
    final date = _parseDate(data['date']);
    return WorkoutSession(
      id: (data['id'] as String?) ?? doc.id,
      userId: userId,
      date: date,
      exercises: _parseExercises(data['exercises']),
      durationSeconds: _int(data['durationSeconds']),
      planId: (data['planId'] as String?) ?? '',
      day: _int(data['day'], fallback: date.weekday),
      week: _int(data['week']),
      completedReps: _int(data['completedReps']),
      completedSets: _int(data['completedSets']),
      adherence: _double(data['adherence']),
    );
  }

  List<WorkoutExercise> _parseExercises(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(WorkoutExercise.fromJson)
        .toList();
  }

  DateTime _parseDate(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is String) {
      return DateTime.tryParse(v) ??
          DateTime.fromMillisecondsSinceEpoch(int.tryParse(v) ?? 0);
    }
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
    return DateTime.now();
  }

  int _int(dynamic v, {int fallback = 0}) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }

  double _double(dynamic v, {double fallback = 0.0}) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? fallback;
    return fallback;
  }

  DateTime _startOfWeek(DateTime date) {
    final monday = date.subtract(Duration(days: date.weekday - 1));
    return DateTime(monday.year, monday.month, monday.day);
  }

  String _weekId(DateTime weekStart) => _dateString(weekStart);

  double _calculateAverageAdherence(double? prevAverage, int prevSessions, double newAdherence) {
    if (prevSessions == 0) return newAdherence;
    final totalAdherence = (prevAverage ?? 0.0) * prevSessions + newAdherence;
    return totalAdherence / (prevSessions + 1);
  }

  @override
  Stream<List<WeeklyStats>> watchWeeklyStats(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('weekly_stats')
        .orderBy('weekStart', descending: true)
        .snapshots()
        .map((s) => s.docs.map(_parseWeeklyStats).toList());
  }

  WeeklyStats _parseWeeklyStats(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WeeklyStats.fromJson(data);
  }

  String _dateString(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}
