import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../entities/program.dart';
import '../repositories/program_repository.dart';

/// HU-3: sugiere automáticamente un plan según nivel del perfil.
class RecommendProgram {
  RecommendProgram(this._repo);
  final ProgramRepository _repo;

  Future<Result<List<Program>>> call(UserProfile profile) async {
    if (profile.level == 'sin_diagnostico') {
      return const Err(
        ValidationFailure('Realiza primero el diagnóstico físico.'),
      );
    }
    final programs = await _repo.fetchProgramsForLevel(profile.level);
    return Success(programs);
  }
}
