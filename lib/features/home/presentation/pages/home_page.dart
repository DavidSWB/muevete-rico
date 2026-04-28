import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/widgets/my_category_card.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_medium_date_box.dart';
import '../../../../shared/widgets/my_secondarytext.dart';
import '../../../../shared/widgets/my_today_activity_card.dart';
import '../../../active_pauses/presentation/pages/pause_settings_page.dart';
import '../../../daily_training/application/training_providers.dart';
import '../../../daily_training/presentation/pages/routine_page.dart';
import '../../../diagnosis/presentation/pages/question_page.dart';
import '../../../plan_customization/presentation/pages/customize_plan_page.dart';
import '../../../profile/application/profile_providers.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../progress/application/progress_providers.dart';
import '../../../recommendations/application/program_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).valueOrNull;
    final history = ref.watch(historyStreamProvider).valueOrNull ?? const [];
    final isTrainingDay = ref.watch(isTrainingDayProvider);
    final asyncRoutine = ref.watch(todayRoutineProvider);

    final weekStart = startOfWeek(DateTime.now());
    final weekDays = List.generate(7, (i) => weekStart.add(Duration(days: i)));
    const labels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final today = DateTime.now();
    final completedDays = history
        .map((s) => DateTime(
            s.completedAt.year, s.completedAt.month, s.completedAt.day))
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
                  text: profile?.level == 'sin_diagnostico'
                      ? 'Realiza tu diagnóstico para empezar.'
                      : 'Nivel: ${profile?.level ?? '-'}',
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
              const SizedBox(height: 24),
              Center(
                child: MyTodayActivityCard(
                  workoutName: _activityName(
                      asyncRoutine.valueOrNull?.title, isTrainingDay, profile),
                  onTap: () =>
                      _onActivityTap(context, ref, isTrainingDay, profile),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MyCategoryCard(
                    type: CategoryType.workout,
                    onTap: () => _openWorkout(context, ref, profile),
                  ),
                  MyCategoryCard(
                    type: CategoryType.activePause,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const PauseSettingsPage(),
                    )),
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

  String _activityName(
      String? routineTitle, bool isTrainingDay, UserProfile? profile) {
    if (profile == null || profile.level == 'sin_diagnostico') {
      return 'Hacer diagnóstico';
    }
    if (!isTrainingDay) return 'Día de descanso';
    return routineTitle ?? 'Cargando...';
  }

  /// HU-13: comportamiento del card "actividad de hoy".
  Future<void> _onActivityTap(BuildContext context, WidgetRef ref,
      bool isTrainingDay, UserProfile? profile) async {
    if (profile == null || profile.level == 'sin_diagnostico') {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const QuestionPage(),
      ));
      return;
    }
    if (!isTrainingDay) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hoy es día de descanso según tu plan.')),
      );
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => const RoutinePage(),
    ));
  }

  Future<void> _openWorkout(
      BuildContext context, WidgetRef ref, UserProfile? profile) async {
    if (profile == null || profile.level == 'sin_diagnostico') {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const QuestionPage(),
      ));
      return;
    }
    final res = await ref.read(recommendProgramProvider).call(profile);
    if (!context.mounted) return;
    switch (res) {
      case Success(value: final programs):
        if (programs.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('No hay programa recomendado todavía.')),
          );
          return;
        }
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => CustomizePlanPage(recommendedProgram: programs.first),
        ));
      case Err(failure: final f):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(f.message)),
        );
    }
  }
}
