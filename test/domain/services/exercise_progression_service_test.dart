import 'package:flutter_test/flutter_test.dart';
import 'package:muevete_rico_mark_1/domain/entities/exercise.dart';
import 'package:muevete_rico_mark_1/domain/entities/exercise_variant.dart';
import 'package:muevete_rico_mark_1/domain/services/exercise_progression_service.dart';
import 'package:muevete_rico_mark_1/domain/value_objects/user_level.dart';

void main() {
  final service = const ExerciseProgressionService();

  group('ExerciseProgressionService', () {
    test('statToLevel maps exact boundaries correctly', () {
      expect(service.statToLevel(0), UserLevel.beginner);
      expect(service.statToLevel(2.9), UserLevel.beginner);
      expect(service.statToLevel(3.0), UserLevel.intermediate);
      expect(service.statToLevel(3.9), UserLevel.intermediate);
      expect(service.statToLevel(4.0), UserLevel.advanced);
    });

    test('effectiveExerciseLevel uses weakest target as limit', () {
      final level = service.effectiveExerciseLevel(
        {'knee': 2.0, 'hip': 3.5},
        ['knee', 'hip'],
      );

      expect(level, UserLevel.beginner);
    });

    test('canPerformVariant returns true only when all targets meet required level', () {
      final exercise = Exercise(
        id: 'ex1',
        name: const {'en': 'Test'},
        description: const {'en': 'Test Desc'},
        imageUrl: '',
        type: 'compound',
        variants: const [],
        targets: const ['knee', 'hip'],
      );
      final variant = ExerciseVariant(
        variantId: 'v1',
        requiredLevel: 'intermediate',
        name: const {'en': 'Variant'},
        description: const {'en': 'Variant Desc'},
        visualPath: '',
      );

      expect(
        service.canPerformVariant(
          exercise: exercise,
          variant: variant,
          userStats: {'knee': 3.0, 'hip': 3.1},
        ),
        isTrue,
      );

      expect(
        service.canPerformVariant(
          exercise: exercise,
          variant: variant,
          userStats: {'knee': 2.5, 'hip': 3.5},
        ),
        isFalse,
      );
    });

    test('selectBestVariant chooses the most advanced valid variant', () {
      final exercise = Exercise(
        id: 'ex2',
        name: const {'en': 'Test'},
        description: const {'en': 'Test Desc'},
        imageUrl: '',
        type: 'compound',
        variants: const [],
        targets: const ['knee'],
      );

      final beginner = ExerciseVariant(
        variantId: 'v1',
        requiredLevel: 'beginner',
        name: const {'en': 'Beginner'},
        description: const {'en': 'Beginner Desc'},
        visualPath: '',
      );
      final intermediate = ExerciseVariant(
        variantId: 'v2',
        requiredLevel: 'intermediate',
        name: const {'en': 'Intermediate'},
        description: const {'en': 'Intermediate Desc'},
        visualPath: '',
      );
      final advanced = ExerciseVariant(
        variantId: 'v3',
        requiredLevel: 'advanced',
        name: const {'en': 'Advanced'},
        description: const {'en': 'Advanced Desc'},
        visualPath: '',
      );

      final chosen = service.selectBestVariant(
        exercise: exercise,
        variants: [beginner, intermediate, advanced],
        userStats: {'knee': 3.2},
      );

      expect(chosen.variantId, 'v2');
    });

    test('selectBestVariant falls back to easiest when no valid variant exists', () {
      final exercise = Exercise(
        id: 'ex3',
        name: const {'en': 'Test'},
        description: const {'en': 'Test Desc'},
        imageUrl: '',
        type: 'compound',
        variants: const [],
        targets: const ['knee'],
      );

      final intermediate = ExerciseVariant(
        variantId: 'v1',
        requiredLevel: 'intermediate',
        name: const {'en': 'Intermediate'},
        description: const {'en': 'Intermediate Desc'},
        visualPath: '',
      );
      final advanced = ExerciseVariant(
        variantId: 'v2',
        requiredLevel: 'advanced',
        name: const {'en': 'Advanced'},
        description: const {'en': 'Advanced Desc'},
        visualPath: '',
      );

      final chosen = service.selectBestVariant(
        exercise: exercise,
        variants: [intermediate, advanced],
        userStats: {'knee': 1.5},
      );

      expect(chosen.variantId, 'v1');
    });
  });
}
