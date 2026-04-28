// domain/repositories/user_repository.dart
import 'package:muevete_rico_mark_1/domain/entities/appUser.dart';

abstract class UserRepository {
  Future<void> saveUser(AppUser user);
  Future<AppUser?> getUser(String uid);
  Future<void> updateProfile(String uid, PhysicalProfile profile);
  Future<void> updateStats(String uid, Map<String, double> newStats);
}