import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repositories/program_repository.dart';
import '../domain/usecases/recommend_program.dart';
import '../infrastructure/firebase_program_repository.dart';

final programRepositoryProvider = Provider<ProgramRepository>(
  (ref) => FirebaseProgramRepository(),
);

final recommendProgramProvider = Provider<RecommendProgram>(
  (ref) => RecommendProgram(ref.watch(programRepositoryProvider)),
);
