import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entities/user_profile.dart';
import '../domain/repositories/profile_repository.dart';

class FirebaseProfileRepository implements ProfileRepository {
  FirebaseProfileRepository([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('usuarios');

  UserProfile _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return UserProfile(
      uid: doc.id,
      username: d['username'] ?? '',
      email: d['email'] ?? '',
      age: d['age'] ?? 0,
      sex: d['sex'] ?? '',
      weight: (d['weight'] ?? 0).toDouble(),
      height: (d['height'] ?? 0).toDouble(),
      stats: Map<String, double>.from(
        (d['stats'] as Map?)?.map(
              (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
            ) ??
            const {},
      ),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      medicalConditions: d['medicalConditions'] as String?,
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
    final batch = _firestore.batch();
    final ref = _users.doc(profile.uid);
    batch.set(ref, {
      ..._toMap(profile),
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(ref.collection('historia').doc('registro_inicial'), {
      'uid': profile.uid,
      'fecha_creacion': FieldValue.serverTimestamp(),
      'logs': const <String, dynamic>{},
    });
    await batch.commit();
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    await _users.doc(profile.uid).update(_toMap(profile));
  }

  @override
  Future<void> updateStats(String uid, Map<String, double> newStats) async {
    await _users.doc(uid).update({'stats': newStats});
  }

  @override
  Future<void> deleteProfile(String uid) => _users.doc(uid).delete();
}
