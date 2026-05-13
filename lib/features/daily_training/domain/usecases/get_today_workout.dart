import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/plan.dart';
import '../../../../domain/entities/plan_day.dart';
import '../../../../domain/entities/progression_rule.dart';
import '../../../../domain/repositories/exercise_repository.dart';
import '../../../../domain/repositories/plan_repository.dart';
import '../../../../domain/repositories/progression_rule_repository.dart';
import '../../../../domain/services/exercise_progression_service.dart';
import '../../../../domain/value_objects/user_level.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../entities/daily_training.dart';

/// HU-8: arma la rutina de hoy a partir del plan activo del perfil.
class GetDailyTrainingUseCase {
  GetDailyTrainingUseCase(
    this.profileRepo,
    this.planRepo,
    this.exerciseRepo,
    this.progressionRuleRepo,
    this.progressionService,
  );

  final ProfileRepository profileRepo;
  final PlanRepository planRepo;
  final ExerciseRepository exerciseRepo;
  final ProgressionRuleRepository progressionRuleRepo;
  final ExerciseProgressionService progressionService;

  Future<DailyTraining?> call(String uid, {PlanDay? forcedDay}) async {
    final profile = await profileRepo.getProfile(uid);
    if (profile == null || !profile.hasPlan) return null;

    final plan = await planRepo.getPlan(profile.activePlanId!);
    if (plan == null || plan.template.isEmpty) return null;

    final selectedDay = forcedDay ?? _selectDay(plan, profile);
    final currentWeek = _resolveCurrentWeek(profile);
    final effectiveWeek = ((currentWeek - 1) % 4) + 1;
    final exercises = await _buildExercises(selectedDay, effectiveWeek, profile);

    return DailyTraining(
      planId: plan.planId,
      day: selectedDay.day,
      week: currentWeek,
      name: selectedDay.name,
      exercises: exercises,
    );
  }

  PlanDay _selectDay(Plan plan, UserProfile profile) {
    final index = profile.totalSessions % plan.template.length;
    return plan.template[index];
  }

  int _resolveCurrentWeek(UserProfile profile) {
    if ((profile.currentWeek ?? 0) > 0) return profile.currentWeek!;
    if (profile.planStartDate != null) {
      final days = DateTime.now().difference(profile.planStartDate!).inDays;
      return (days ~/ 7) + 1;
    }
    return 1;
  }

  Future<List<DailyTrainingExercise>> _buildExercises(
    PlanDay selectedDay,
    int effectiveWeek,
    UserProfile profile,
  ) async {
    final ids = selectedDay.exercises.map((e) => e.exerciseId).toList();
    final exercises = await exerciseRepo.getExercises(ids);
    final rules = await progressionRuleRepo.getRules();

    return selectedDay.exercises.map((exerciseRef) {
      final exercise = exercises.firstWhere(
        (item) => item.id == exerciseRef.exerciseId,
        orElse: () => Exercise(
          id: exerciseRef.exerciseId,
          name: const {'es': 'Ejercicio desconocido', 'en': 'Unknown exercise'},
          description: const {},
          imageUrl: '',
          type: exerciseRef.type,
          variants: const [],
          targets: const [],
        ),
      );

      final variant = exercise.variants.isNotEmpty
          ? progressionService.selectBestVariant(
              exercise: exercise,
              variants: exercise.variants,
              userStats: profile.stats,
            )
          : null;

      final effectiveLevel = variant?.requiredUserLevel ??
          progressionService.effectiveExerciseLevel(profile.stats, exercise.targets);

      final rule = _findRule(rules, exercise.type, effectiveLevel);
      final step = rule?.stepForWeek(effectiveWeek) ??
          ProgressionRuleStep(week: effectiveWeek, sets: 3, reps: 10);

      return DailyTrainingExercise(
        exerciseId: exercise.id,
        variantId: variant?.variantId ?? '',
        requiredLevel: variant?.requiredUserLevel.value ?? effectiveLevel.value,
        targets: exercise.targets,
        name: variant?.name ?? exercise.name,
        description: variant?.description ?? exercise.description,
        imageUrl: variant?.visualPath.isNotEmpty == true
            ? variant!.visualPath
            : exercise.imageUrl,
        type: exercise.type,
        sets: step.sets,
        reps: step.reps,
        duration: step.duration,
      );
    }).toList();
  }

  ProgressionRule? _findRule(
    List<ProgressionRule> rules,
    String type,
    UserLevel level,
  ) {
    if (rules.isEmpty) return null;

    final normalizedType = type.toLowerCase().trim();
    final normalizedLevel = level.value;
    final directKey = '$normalizedType\_$normalizedLevel';

    return rules.firstWhere(
      (rule) {
        final ruleType = rule.type.toLowerCase().trim();
        final ruleLevel = userLevelFromString(rule.level).value;
        return ruleType == directKey ||
            (ruleType == normalizedType && ruleLevel == normalizedLevel);
      },
      orElse: () => rules.firstWhere(
        (rule) => rule.type.toLowerCase().trim() == normalizedType,
        orElse: () => rules.first,
      ),
    );
  }
}
