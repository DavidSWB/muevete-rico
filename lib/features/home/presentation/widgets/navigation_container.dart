import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../active_pauses/presentation/pages/pause_settings_page.dart';
import '../../../daily_training/application/training_providers.dart';
import '../../../daily_training/domain/entities/daily_training.dart';
import '../../../daily_training/presentation/pages/routine_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../progress/application/progress_providers.dart';
import '../../../progress/presentation/pages/progress_page.dart';
import '../pages/home_page.dart';

/// Bottom-nav del MVP: Inicio · Entrenamiento (rutina de hoy) ·
/// Progreso · Perfil · Pausas.
class NavigationContainer extends StatefulWidget {
  const NavigationContainer({super.key});

  @override
  State<NavigationContainer> createState() => _NavigationContainerState();
}

class _NavigationContainerState extends State<NavigationContainer> {
  int _index = 0;

  late final List<Widget> _pages = <Widget>[
    const HomePage(),
    const _TodayWorkoutTab(),
    const ProgressPage(),
    const ProfilePage(),
    const PauseSettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Entrenamiento',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: 'Progreso',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Pausas'),
        ],
      ),
    );
  }
}

/// HU-8 / HU-13: tab que muestra la rutina de hoy. Si el usuario ya entrenó
/// hoy ofrece "Repetir" o "Volver".
class _TodayWorkoutTab extends ConsumerStatefulWidget {
  const _TodayWorkoutTab();

  @override
  ConsumerState<_TodayWorkoutTab> createState() => _TodayWorkoutTabState();
}

class _TodayWorkoutTabState extends ConsumerState<_TodayWorkoutTab> {
  bool _dialogShown = false;

  @override
  Widget build(BuildContext context) {
    final asyncWorkout = ref.watch(todayWorkoutProvider);

    return asyncWorkout.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (workout) {
        if (workout == null) return const _EmptyTodayWorkout();
        return _WithTrainedGuard(workout: workout, dialogShown: _dialogShown,
            onDialogShown: () => _dialogShown = true);
      },
    );
  }
}

class _WithTrainedGuard extends ConsumerWidget {
  const _WithTrainedGuard({
    required this.workout,
    required this.dialogShown,
    required this.onDialogShown,
  });

  final DailyTraining workout;
  final bool dialogShown;
  final VoidCallback onDialogShown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasTrainedAsync = ref.watch(hasTrainedTodayProvider);
    return hasTrainedAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (hasTrained) {
        if (hasTrained && !dialogShown) {
          onDialogShown();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Ya entrenaste hoy'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      final navState = context.findAncestorStateOfType<_NavigationContainerState>();
                      if (navState != null) {
                        navState.setState(() => navState._index = 0);
                      }
                    },
                    child: const Text('Volver'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Repetir rutina'),
                  ),
                ],
              ),
            );
          });
        }
        return RoutinePage(workout: workout);
      },
    );
  }
}

class _EmptyTodayWorkout extends StatelessWidget {
  const _EmptyTodayWorkout();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.info, size: 48, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No hay entrenamiento asignado para hoy',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
