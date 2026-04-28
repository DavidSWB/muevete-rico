// lib/providers/user_provider.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:muevete_rico_mark_1/domain/repositories/user_repository.dart';
import '../../infrastructure/repositories/firebase_user_repository.dart';
import '../../services/user_service.dart';
import '../../domain/entities/appUser.dart';

// Repository provider (singleton)
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return FirebaseUserRepository();
});

// Service provider
final userServiceProvider = Provider<UserService>((ref) {
  final repo = ref.watch(userRepositoryProvider);
  return UserService(repo);
});

// Provider that listens for current user changes (authenticated)
final currentUserProvider = FutureProvider<User?>((ref) async {
  final firebaseUser = FirebaseAuth.instance.currentUser;
  if (firebaseUser == null) return null;
  final repo = ref.watch(userRepositoryProvider);
  return await repo.getUser(firebaseUser.uid);
});

// Provider to update stats (StateNotifier example for mutability)
final userStatsProvider = StateNotifierProvider<UserStatsNotifier, Map<String, double>>((ref) {
  final service = ref.watch(userServiceProvider);
  // Complex initialization can be handled here; simplified for this example
  return UserStatsNotifier(service);
});

class UserStatsNotifier extends StateNotifier<Map<String, double>> {
  final UserService _service;
  UserStatsNotifier(this._service) : super({});

  void loadStats(AppUser user) {
    state = user.stats;
  }

  Future<void> updateStats(String uid, Map<String, double> newStats) async {
    // Call the repository through the service
    await _service.repository.updateStats(uid, newStats);
    state = newStats;
  }
}