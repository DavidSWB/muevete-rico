import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entities/user_profile.dart';
import '../domain/repositories/profile_repository.dart';

/// Adapter Firestore para `users/{uid}`.
///
/// Schema canónico (ver `colecciones_1.5.docx`):
/// ```
/// users/{uid}: {
///   email, username, age, sex, weight, height,
///   stats: {ankle, knee, hip, shoulder},
///   medicalConditions?,
///   createdAt,
///   training: { activePlanId?, planStartDate?, currentWeek? },
///   progressSummary: { totalSessions },
/// }
/// ```
///
/// Lectura tolerante: si encuentra los campos a top-level (data antigua), los
/// usa como fallback. Escritura siempre canónica.
class FirebaseProfileRepository implements ProfileRepository {
  FirebaseProfileRepository([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  UserProfile _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    final training = (d['training'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final summary = (d['progressSummary'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};

    return UserProfile(
      uid: doc.id,
      username: _str(d['username']),
      email: _str(d['email']),
      age: _int(d['age']),
      sex: _str(d['sex']),
      weight: _double(d['weight']),
      height: _double(d['height']),
      stats: _doubleMap(d['stats']),
      createdAt: _date(d['createdAt']) ?? DateTime.now(),
      medicalConditions: _strOrNull(d['medicalConditions']),
      activePlanId:
          _strOrNull(training['activePlanId']) ?? _strOrNull(d['activePlanId']),
      planStartDate:
          _date(training['planStartDate']) ?? _date(d['planStartDate']),
      currentWeek:
          _intOrNull(training['currentWeek']) ?? _intOrNull(d['currentWeek']),
      totalSessions: _int(summary['totalSessions']),
    );
  }

  Map<String, dynamic> _toMap(UserProfile p) => {
        'username': p.username,
        'email': p.email,
        'age': p.age,
        'sex': p.sex,
        'weight': p.weight,
        'height': p.height,
        'stats': p.stats,
        'medicalConditions': p.medicalConditions,
        'training': {
          'activePlanId': p.activePlanId,
          'planStartDate': p.planStartDate?.toIso8601String(),
          'currentWeek': p.currentWeek,
        },
        'progressSummary': {
          'totalSessions': p.totalSessions,
        },
      };

  @override
  Future<UserProfile?> getProfile(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return _fromDoc(doc);
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _users.doc(uid).snapshots().map(
          (doc) => doc.exists ? _fromDoc(doc) : null,
        );
  }

  @override
  Future<void> createProfile(UserProfile profile) async {
    await _users.doc(profile.uid).set({
      ..._toMap(profile),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    await _users.doc(profile.uid).set(_toMap(profile), SetOptions(merge: true));
  }

  @override
  Future<void> updateStats(String uid, Map<String, double> newStats) async {
    await _users.doc(uid).set({'stats': newStats}, SetOptions(merge: true));
  }

  @override
  Future<void> deleteProfile(String uid) => _users.doc(uid).delete();

  // Parsers tolerantes.
  String _str(dynamic v) => v is String ? v : (v?.toString() ?? '');
  String? _strOrNull(dynamic v) {
    if (v is String) return v.isEmpty ? null : v;
    return v?.toString();
  }

  int _int(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  int? _intOrNull(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  double _double(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }

  DateTime? _date(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is String) return DateTime.tryParse(v);
    return null;
  }

  Map<String, double> _doubleMap(dynamic v) {
    if (v is! Map) return const {};
    return Map<String, double>.from(
      v.map((k, val) => MapEntry(k.toString(), _double(val))),
    );
  }
}
