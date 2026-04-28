import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_quizexercisepicture.dart';
import '../../../../shared/widgets/my_secondarytext.dart';
import '../../application/training_providers.dart';
import '../../domain/entities/daily_routine.dart';
import '../../domain/entities/exercise.dart';

/// HU-8: muestra la rutina del día y permite ejecutarla. Al terminar
/// se invoca CompleteRoutine que registra la sesión (HU-13).
class RoutinePage extends ConsumerStatefulWidget {
  const RoutinePage({super.key});

  @override
  ConsumerState<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends ConsumerState<RoutinePage> {
  int _index = 0;
  int _remaining = 0;
  Timer? _timer;
  DateTime? _startedAt;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start(DailyRoutine r) {
    _startedAt = DateTime.now();
    _running = true;
    _tickFor(r.exercises[_index]);
  }

  void _tickFor(Exercise e) {
    _timer?.cancel();
    setState(() => _remaining = e.durationSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining -= 1);
      if (_remaining <= 0) _next();
    });
  }

  void _next() {
    final r = ref.read(todayRoutineProvider).valueOrNull;
    if (r == null) return;
    _timer?.cancel();
    if (_index + 1 >= r.exercises.length) {
      _finish(r);
      return;
    }
    setState(() => _index += 1);
    _tickFor(r.exercises[_index]);
  }

  Future<void> _finish(DailyRoutine r) async {
    _timer?.cancel();
    setState(() => _running = false);
    final uid = ref.read(authUidProvider);
    if (uid == null) return;
    final dur = _startedAt != null
        ? DateTime.now().difference(_startedAt!)
        : r.totalDuration;
    await ref.read(completeRoutineProvider).call(
          uid: uid,
          routine: r,
          actualDuration: dur,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('¡Rutina completada!')),
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final asyncRoutine = ref.watch(todayRoutineProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: asyncRoutine.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (r) {
          if (r == null || r.exercises.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No hay rutina disponible aún. Completa tu diagnóstico.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final ex = r.exercises[_index];
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: MyHeadingOne(text: r.title),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: MySecondarytext(
                    text:
                        'Ejercicio ${_index + 1} de ${r.exercises.length} · Nivel ${r.level}',
                  ),
                ),
                MyQuizExercisePicture(imagePath: ex.imageUrl),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    ex.name,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(ex.description),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    _running
                        ? '$_remaining s'
                        : '${ex.durationSeconds} s',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                MyButton(
                  text: _running ? 'Siguiente' : 'Comenzar',
                  onTap: () => _running ? _next() : _start(r),
                ),
                const SizedBox(height: 12),
                if (_running)
                  Center(
                    child: TextButton(
                      onPressed: () => _finish(r),
                      child: const Text('Terminar ahora'),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
