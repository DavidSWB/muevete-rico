import '../entities/training_session.dart';
import '../repositories/progress_repository.dart';

class LogSession {
  LogSession(this._repo);
  final ProgressRepository _repo;

  Future<void> call(String uid, TrainingSession session) =>
      _repo.logSession(uid, session);
}
