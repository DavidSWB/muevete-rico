import '../../../profile/domain/repositories/profile_repository.dart';
import '../entities/diagnosis_result.dart';
import '../entities/question.dart';
import '../repositories/diagnosis_repository.dart';

/// HU-2 CA-1 + HU-3: calcula stats por categoría, persiste resultado y
/// actualiza el perfil para que la recomendación de programa cambie.
class SubmitDiagnosis {
  SubmitDiagnosis({
    required this.diagnosisRepo,
    required this.profileRepo,
  });

  final DiagnosisRepository diagnosisRepo;
  final ProfileRepository profileRepo;

  Future<DiagnosisResult> call({
    required String uid,
    required List<Question> questions,
    required Map<int, int> answers,
  }) async {
    final perCategory = <String, List<int>>{};
    answers.forEach((index, value) {
      final q = questions[index];
      for (final cat in q.categories) {
        perCategory.putIfAbsent(cat, () => []).add(value);
      }
    });

    final stats = <String, double>{};
    perCategory.forEach((cat, scores) {
      final avg = scores.reduce((a, b) => a + b) / scores.length;
      stats[cat] = double.parse(avg.toStringAsFixed(2));
    });

    final result = DiagnosisResult(stats: stats, takenAt: DateTime.now());
    await diagnosisRepo.saveResult(uid, result);
    await profileRepo.updateStats(uid, stats);
    await diagnosisRepo.clearPartialProgress(uid);
    return result;
  }
}
