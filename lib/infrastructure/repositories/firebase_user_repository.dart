import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/appUser.dart';
import 'user_repository.dart';

class FirebaseUserRepository implements UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<AppUser?> getUser(String uid) async {
    final doc = await _firestore.collection('usuarios').doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    return AppUser(
      id: uid,
      username: data['username'],
      email: data['email'],
      age: data['age'],
      sex: data['sex'],
      weight: (data['weight'] as num).toDouble(),
      height: (data['height'] as num).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      stats: Map<String, double>.from(data['stats'] ?? {}),
    );
  }

  @override
  Future<void> saveUser(AppUser user) async {
    await _firestore.collection('usuarios').doc(user.id).set({
      'username': user.username,
      'email': user.email,
      'age': user.age,
      'sex': user.sex,
      'weight': user.weight,
      'height': user.height,
      'createdAt': FieldValue.serverTimestamp(),
      'stats': user.stats,
    });
  }

  @override
  Future<void> updateStats(String uid, Map<String, double> newStats) async {
    await _firestore.collection('usuarios').doc(uid).update({'stats': newStats});
  }

  @override
  Future<void> deleteUser(String uid) async {
    await _firestore.collection('usuarios').doc(uid).delete();
  }
}