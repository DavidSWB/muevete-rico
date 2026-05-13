import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/my_category_card.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_medium_date_box.dart';
import '../../../../shared/widgets/my_secondarytext.dart';
import '../../../../shared/widgets/my_today_activity_card.dart';
import '../../../active_pauses/presentation/pages/pause_settings_page.dart';
import '../../../daily_training/application/training_providers.dart';
import '../../../daily_training/domain/entities/daily_training.dart';
import '../../../daily_training/presentation/pages/routine_page.dart';
import '../../../profile/application/profile_providers.dart';
import '../../../progress/application/progress_providers.dart';

/// HU-13: Home con tarjeta "Actividad de hoy", semana, y atajos a las
/// secciones MVP. Si no hay entrenamiento programado muestra un mensaje.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).valueOrNull;
    final history = ref.watch(workoutHistoryProvider).valueOrNull ?? const [];
    final asyncWorkout = ref.watch(todayWorkoutProvider);

    final weekStart = startOfWeek(DateTime.now());
    final weekDays = List.generate(7, (i) => weekStart.add(Duration(days: i)));
    const labels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final today = DateTime.now();
    final completedDays = history
        .map((s) => DateTime(s.date.year, s.date.month, s.date.day))
        .toSet();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child:
                    MyHeadingOne(text: '¡Hola, ${profile?.username ?? ''}!'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: MySecondarytext(
                  text: 'Nivel: ${profile?.level ?? '-'}',
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (i) {
                      final d = weekDays[i];
                      final state = isSameDay(d, today)
                          ? DateBoxState.today
                          : completedDays.any((c) => isSameDay(c, d))
                              ? DateBoxState.done
                              : DateBoxState.notDone;
                      return MyMediumDateBox(
                        weekDay: labels[i],
                        date: d.day,
                        state: state,
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: MyTodayActivityCard(
                  workoutName: _activityName(asyncWorkout.valueOrNull),
                  onTap: () =>
                      _onActivityTap(context, asyncWorkout.valueOrNull),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MyCategoryCard(
                    type: CategoryType.workout,
                    onTap: () =>
                        _onActivityTap(context, asyncWorkout.valueOrNull),
                  ),
                  MyCategoryCard(
                    type: CategoryType.activePause,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PauseSettingsPage(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _activityName(DailyTraining? workout) {
    if (workout == null) return 'No hay entrenamiento disponible';
    return workout.name['es'] ?? workout.name['en'] ?? 'Entrenamiento';
  }

  Future<void> _onActivityTap(
    BuildContext context,
    DailyTraining? workout,
  ) async {
    if (workout == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay entrenamiento disponible.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RoutinePage(workout: workout)),
    );
  }
}
