import '../entities/exercise.dart';
import '../entities/exercise_variant.dart';
import '../value_objects/user_level.dart';

/// Servicio de dominio que selecciona la variante apropiada según las stats del usuario.
class ExerciseProgressionService {
  const ExerciseProgressionService();

  UserLevel statToLevel(double stat) => userLevelFromStat(stat);

  UserLevel effectiveExerciseLevel(
    Map<String, double> userStats,
    List<String> exerciseTargets,
  ) {
    final normalizedTargets = exerciseTargets
        .map(_normalizeTargetName)
        .where((target) => target.isNotEmpty)
        .toList();

    if (normalizedTargets.isEmpty) {
      if (userStats.isEmpty) return UserLevel.beginner;
      final average = userStats.values.fold<double>(0, (sum, value) => sum + value) / userStats.length;
      return statToLevel(average);
    }

    final targetLevels = normalizedTargets.map((target) {
      final stat = userStats[target.toLowerCase()] ?? 0.0;
      return statToLevel(stat);
    }).toList();

    return targetLevels.reduce((current, next) => current.rank <= next.rank ? current : next);
  }

  bool canPerformVariant({
    required Exercise exercise,
    required ExerciseVariant variant,
    required Map<String, double> userStats,
  }) {
    final normalizedTargets = exercise.targets
        .map(_normalizeTargetName)
        .where((target) => target.isNotEmpty)
        .toList();

    if (normalizedTargets.isEmpty) {
      return true;
    }

    final variantLevel = userLevelFromString(variant.requiredLevel);
    return normalizedTargets.every((target) {
      final stat = userStats[target.toLowerCase()] ?? 0.0;
      final profileLevel = statToLevel(stat);
      return profileLevel.rank >= variantLevel.rank;
    });
  }

  ExerciseVariant selectBestVariant({
    required Exercise exercise,
    required List<ExerciseVariant> variants,
    required Map<String, double> userStats,
  }) {
    if (variants.isEmpty) {
      throw ArgumentError.value(variants, 'variants', 'Se requiere al menos una variante.');
    }

    final validVariants = variants.where((variant) {
      return canPerformVariant(
        exercise: exercise,
        variant: variant,
        userStats: userStats,
      );
    }).toList();

    if (validVariants.isNotEmpty) {
      validVariants.sort(_descendingByLevel);
      return validVariants.first;
    }

    final fallback = List<ExerciseVariant>.from(variants)
      ..sort(_ascendingByLevel);
    return fallback.first;
  }

  int _descendingByLevel(ExerciseVariant a, ExerciseVariant b) {
    final aLevel = userLevelFromString(a.requiredLevel).rank;
    final bLevel = userLevelFromString(b.requiredLevel).rank;
    return bLevel.compareTo(aLevel);
  }

  int _ascendingByLevel(ExerciseVariant a, ExerciseVariant b) {
    final aLevel = userLevelFromString(a.requiredLevel).rank;
    final bLevel = userLevelFromString(b.requiredLevel).rank;
    return aLevel.compareTo(bLevel);
  }

  String _normalizeTargetName(String target) {
    final lower = target.trim().toLowerCase();
    if (lower.contains('rodilla') || lower.contains('knee')) return 'knee';
    if (lower.contains('tobillo') || lower.contains('ankle')) return 'ankle';
    if (lower.contains('cintura') || lower.contains('waist') || lower.contains('hip')) return 'hip';
    if (lower.contains('hombro') || lower.contains('shoulder')) return 'shoulder';
    return lower;
  }
}
