import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/workout_session.dart';
import '../../../../domain/entities/workout_exercise.dart';
import '../../../../domain/entities/workout_set.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../application/training_providers.dart';
import '../../domain/entities/daily_training.dart';

/// HU-8: rutina del día. Al terminar registra la sesión vía
/// `CompleteWorkoutUseCase`, que actualiza el progreso y dispara la
/// re-evaluación del `todayWorkoutProvider`.
class RoutinePage extends ConsumerStatefulWidget {
  const RoutinePage({super.key, required this.workout});

  final DailyTraining workout;

  @override
  ConsumerState<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends ConsumerState<RoutinePage> {
  DateTime? _startedAt;
  bool _isSaving = false;
  final Map<String, List<bool>> _completedSets = {}; // exerciseId -> list of completed sets
  late final List<String> _exerciseIds;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    _exerciseIds = widget.workout.exercises.map((e) => e.exerciseId).toList(growable: false);
    // Initialize completed sets for each exercise
    for (final exercise in widget.workout.exercises) {
      _completedSets[exercise.exerciseId] = List.filled(exercise.sets, false);
    }
  }

  void _toggleSet(String exerciseId, int setIndex) {
    setState(() {
      _completedSets[exerciseId]![setIndex] = !_completedSets[exerciseId]![setIndex];
    });
  }

  int _getCompletedSets() {
    return _completedSets.values.expand((sets) => sets).where((completed) => completed).length;
  }

  int _getCompletedReps() {
    int totalReps = 0;
    for (final exercise in widget.workout.exercises) {
      final completedSets = _completedSets[exercise.exerciseId]!.where((completed) => completed).length;
      totalReps += completedSets * exercise.reps;
    }
    return totalReps;
  }

  double _calculateAdherence() {
    final totalPrescribedSets = widget.workout.exercises.fold<int>(0, (sum, e) => sum + e.sets);
    final completedSets = _getCompletedSets();
    return totalPrescribedSets > 0 ? completedSets / totalPrescribedSets : 0.0;
  }

  void _showConfirmationDialog() {
    final adherence = _calculateAdherence();
    final isComplete = adherence >= 0.99;
    
    if (isComplete) {
      _finishWorkout();
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('¿Terminar Entrenamiento?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Aún no has completado todos los sets. Ten en cuenta:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Text(
              'Progreso: ${(adherence * 100).round()}%',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Si terminas ahora, esta sesión se registrará con el progreso actual, pero tu adherencia será menor que si completaras todos los sets.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Seguir entrenando'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _finishWorkout();
            },
            child: const Text('Terminar de todas formas'),
          ),
        ],
      ),
    );
  }

  Future<void> _finishWorkout() async {
    if (_isSaving) return;

    if (mounted) {
      setState(() => _isSaving = true);
    }

    try {
      final uid = ref.read(authUidProvider);
      if (uid == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error: Usuario no autenticado')),
          );
        }
        return;
      }

      final now = DateTime.now();
      final duration = _startedAt != null ? now.difference(_startedAt!) : Duration.zero;

      // Create WorkoutExercise with actual completed sets
      final workoutExercises = widget.workout.exercises.map((e) {
        final sets = List.generate(e.sets, (index) => WorkoutSet(
          reps: e.reps,
          completed: _completedSets[e.exerciseId]![index],
        ));
        return WorkoutExercise(
          exerciseId: e.exerciseId,
          variantId: e.variantId,
          sets: sets,
          prescribedSets: e.sets,
          prescribedReps: e.reps,
          prescribedDuration: e.duration,
          requiredLevel: e.requiredLevel,
          targets: e.targets,
        );
      }).toList();

      final session = WorkoutSession(
        id: '${uid}_${now.millisecondsSinceEpoch}',
        userId: uid,
        date: now,
        exercises: workoutExercises,
        durationSeconds: duration.inSeconds,
        planId: widget.workout.planId,
        day: widget.workout.day,
        week: widget.workout.week,
        completedReps: _getCompletedReps(),
        completedSets: _getCompletedSets(),
        adherence: _calculateAdherence(),
      );

      await ref.read(completeWorkoutProvider).call(session);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Rutina completada!')),
      );
      // Regresar a la pantalla anterior, normalmente HomePage.
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncExercises = ref.watch(exercisesProvider(_exerciseIds));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text('${_getCompletedSets()}/${widget.workout.exercises.fold<int>(0, (sum, e) => sum + e.sets)} sets'),
      ),
      body: asyncExercises.when(
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('Cargando ${_exerciseIds.length} ejercicios...'),
            ],
          ),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (exercises) {
          if (exercises.isEmpty) {
            return const Center(
              child: Text('No se pudieron cargar los ejercicios'),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: widget.workout.exercises.length,
                  itemBuilder: (context, index) {
                    final dailyExercise = widget.workout.exercises[index];
                    final exercise = exercises.firstWhere(
                      (e) => e.id == dailyExercise.exerciseId,
                      orElse: () => Exercise(
                        id: dailyExercise.exerciseId,
                        name: dailyExercise.name,
                        description: dailyExercise.description,
                        imageUrl: dailyExercise.imageUrl,
                        type: dailyExercise.type,
                        variants: const [],
                        targets: const [],
                      ),
                    );

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    image: exercise.imageUrl.isNotEmpty
                                        ? DecorationImage(
                                            image: NetworkImage(exercise.imageUrl),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                    color: AppColors.softGrey,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        exercise.name['es'] ?? exercise.name['en'] ?? 'Ejercicio',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${dailyExercise.sets} sets x ${dailyExercise.reps} reps',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(exercise.description['es'] ?? exercise.description['en'] ?? ''),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: List.generate(dailyExercise.sets, (setIndex) {
                                final isCompleted = _completedSets[dailyExercise.exerciseId]![setIndex];
                                return FilterChip(
                                  label: Text('Set ${setIndex + 1}'),
                                  selected: isCompleted,
                                  onSelected: (selected) => _toggleSet(dailyExercise.exerciseId, setIndex),
                                  selectedColor: AppColors.primary.withValues(alpha: 0.2),
                                  checkmarkColor: AppColors.primary,
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Progreso: ${(_calculateAdherence() * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    MyButton(
                      text: _isSaving ? 'Guardando...' : 'Terminar Rutina',
                      onTap: _showConfirmationDialog,
                      enabled: !_isSaving,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
