import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class GetProfile {
  GetProfile(this._repo);
  final ProfileRepository _repo;

  Future<UserProfile?> call(String uid) => _repo.getProfile(uid);
  Stream<UserProfile?> watch(String uid) => _repo.watchProfile(uid);
}
