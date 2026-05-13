import '../entities/exercise.dart';

abstract class ExerciseRepository {
  Future<Exercise?> getExercise(String id);
  Future<List<Exercise>> getExercises(List<String> ids);
}