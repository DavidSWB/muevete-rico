import '../entities/question.dart';
import '../repositories/diagnosis_repository.dart';

class GetQuestions {
  GetQuestions(this._repo);
  final DiagnosisRepository _repo;
  Future<List<Question>> call() => _repo.fetchQuestions();
}
