import '../entities/diagnosis_result.dart';
import '../entities/question.dart';

abstract class DiagnosisRepository {
  Future<List<Question>> fetchQuestions();
  Future<void> saveResult(String uid, DiagnosisResult result);
  Future<void> savePartialProgress(String uid, DiagnosisProgress progress);
  Future<DiagnosisProgress?> loadPartialProgress(String uid);
  Future<void> clearPartialProgress(String uid);
}
