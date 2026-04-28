import '../entities/training_session.dart';
import '../repositories/progress_repository.dart';

class GetHistory {
  GetHistory(this._repo);
  final ProgressRepository _repo;

  Future<List<TrainingSession>> call(String uid) => _repo.fetchHistory(uid);
  Stream<List<TrainingSession>> watch(String uid) => _repo.watchHistory(uid);
}
