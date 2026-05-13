import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/application/profile_providers.dart';
import '../domain/repositories/diagnosis_repository.dart';
import '../domain/usecases/get_questions.dart';
import '../domain/usecases/manage_partial_progress.dart';
import '../domain/usecases/submit_diagnosis.dart';
import '../infrastructure/firebase_diagnosis_repository.dart';

final diagnosisRepositoryProvider = Provider<DiagnosisRepository>(
  (ref) => FirebaseDiagnosisRepository(),
);

final getQuestionsProvider = Provider<GetQuestions>(
  (ref) => GetQuestions(ref.watch(diagnosisRepositoryProvider)),
);

final submitDiagnosisProvider = Provider<SubmitDiagnosis>(
  (ref) => SubmitDiagnosis(
    diagnosisRepo: ref.watch(diagnosisRepositoryProvider),
    profileRepo: ref.watch(profileRepositoryProvider),
  ),
);

final savePartialProgressProvider = Provider<SavePartialProgress>(
  (ref) => SavePartialProgress(ref.watch(diagnosisRepositoryProvider)),
);

final loadPartialProgressProvider = Provider<LoadPartialProgress>(
  (ref) => LoadPartialProgress(ref.watch(diagnosisRepositoryProvider)),
);
