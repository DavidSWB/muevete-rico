import '../models/appUser.dart';

abstract class UserRepository {
  Future<AppUser?> getUser(String uid);
  Future<void> saveUser(AppUser userio);
  Future<void> updateStats(String uid, Map<String, double> newStats);
  Future<void> deleteUser(String uid);
}