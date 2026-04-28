import '../entities/program.dart';

abstract class ProgramRepository {
  Future<List<Program>> fetchProgramsForLevel(String level);
}
