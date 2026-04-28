import '../entities/training_session.dart';

abstract class ProgressRepository {
  Future<void> logSession(String uid, TrainingSession session);
  Future<List<TrainingSession>> fetchHistory(String uid, {int limit = 60});
  Stream<List<TrainingSession>> watchHistory(String uid);
}
