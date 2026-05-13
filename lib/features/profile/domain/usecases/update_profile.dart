import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

/// HU-6: actualiza datos físicos editables y valida rangos.
class UpdateProfile {
  UpdateProfile(this._repo);
  final ProfileRepository _repo;

  Future<Result<UserProfile>> call({
    required UserProfile current,
    required String ageRaw,
    required String weightRaw,
    required String heightRaw,
    String? medicalConditions,
  }) async {
    final age = int.tryParse(ageRaw);
    final weight = double.tryParse(weightRaw);
    final height = double.tryParse(heightRaw);

    if (age == null || weight == null || height == null) {
      return const Err(ValidationFailure('Ingresa valores numéricos válidos.'));
    }
    if (age < 5 || age > 120) {
      return const Err(ValidationFailure('Edad fuera de rango.'));
    }
    if (weight < 20 || weight > 300) {
      return const Err(ValidationFailure('Peso fuera de rango (20–300 kg).'));
    }
    if (height < 80 || height > 250) {
      return const Err(
        ValidationFailure('Estatura fuera de rango (80–250 cm).'),
      );
    }

    final updated = current.copyWith(
      age: age,
      weight: weight,
      height: height,
      medicalConditions: medicalConditions,
    );
    await _repo.updateProfile(updated);
    return Success(updated);
  }
}
