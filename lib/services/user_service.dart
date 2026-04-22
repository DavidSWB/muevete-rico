import '../models/appUser.dart';
import '../repositories/user_repository.dart';

class UserService {
  final UserRepository repository;

  UserService(this.repository);

  Future<AppUser> registerUser(AppUser user) async {
    if (user.age < 18) throw Exception('Minimum age is 18 years');
    await repository.saveUser(user);
    return user;
  }

  Future<double> calculateAverageHability(AppUser user) async {
    final values = user.stats.values;
    if (values.isEmpty) return 0.0;
    return values.reduce((a, b) => a + b) / values.length;
  }

}