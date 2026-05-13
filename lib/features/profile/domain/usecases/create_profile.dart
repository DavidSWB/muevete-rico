import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

/// HU-1 (paso 2): valida y persiste el perfil físico inicial.
///
/// El perfil se crea sin diagnóstico y sin plan activo. El onboarding
/// (diagnóstico → recomendación → personalización) los completa después.
class CreateProfile {
  CreateProfile(this._repo);
  final ProfileRepository _repo;

  Future<Result<UserProfile>> call({
    required String uid,
    required String username,
    required String email,
    required String ageRaw,
    required String sex,
    required String weightRaw,
    required String heightRaw,
    String? medicalConditions,
  }) async {
    if (ageRaw.isEmpty || weightRaw.isEmpty || heightRaw.isEmpty) {
      return const Err(ValidationFailure('Completa todos los campos.'));
    }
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
      return const Err(ValidationFailure('Peso fuera de rango.'));
    }
    if (height < 80 || height > 250) {
      return const Err(ValidationFailure('Estatura fuera de rango.'));
    }

    final profile = UserProfile(
      uid: uid,
      username: username,
      email: email,
      age: age,
      sex: sex,
      weight: weight,
      height: height,
      // stats arranca en ceros; `hasDiagnosis` lo detecta y el AuthGate
      // manda al paso de diagnóstico.
      stats: const {'ankle': 0.0, 'knee': 0.0, 'hip': 0.0, 'shoulder': 0.0},
      createdAt: DateTime.now(),
      medicalConditions: medicalConditions,
    );
    await _repo.createProfile(profile);
    return Success(profile);
  }
}
