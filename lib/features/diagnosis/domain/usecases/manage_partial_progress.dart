import '../entities/diagnosis_result.dart';
import '../repositories/diagnosis_repository.dart';

/// HU-2 CA-2: guardar y reanudar progreso parcial.
class SavePartialProgress {
  SavePartialProgress(this._repo);
  final DiagnosisRepository _repo;

  Future<void> call(String uid, Map<int, int> answers) {
    return _repo.savePartialProgress(
      uid,
      DiagnosisProgress(answers: answers, updatedAt: DateTime.now()),
    );
  }
}

class LoadPartialProgress {
  LoadPartialProgress(this._repo);
  final DiagnosisRepository _repo;
  Future<DiagnosisProgress?> call(String uid) => _repo.loadPartialProgress(uid);
}
