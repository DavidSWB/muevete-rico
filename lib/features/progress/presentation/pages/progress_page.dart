import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../domain/entities/workout_session.dart';
import '../../application/progress_providers.dart' as progress_providers;

/// HU-4: visualización de progreso con gráfico de barras semanal.
class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeklyStats = ref.watch(progress_providers.weeklyStatsProvider);
    final history = ref.watch(progress_providers.workoutHistoryProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: weeklyStats.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (stats) {
            if (stats.isEmpty) {
              return const _EmptyState();
            }
            return history.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (sessions) {
                final daily = _groupByDay(sessions);
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const SizedBox(height: 20),
                    const MyHeadingOne(text: 'Tu progreso'),
                    const SizedBox(height: 20),
                    if (progress_providers.isInactive(sessions)) const _InactivityBanner(),
                    const SizedBox(height: 16),
                    Container(
                      height: 240,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardBlue,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: BarChart(_chartData(daily)),
                    ),
                    const SizedBox(height: 20),
                    _Stat(
                      label: 'Total de entrenamientos',
                      value: stats.fold<int>(0, (sum, s) => sum + s.sessions).toString(),
                    ),
                    _Stat(
                      label: 'Total de reps',
                      value: stats.fold<int>(0, (sum, s) => sum + s.totalReps).toString(),
                    ),
                    _Stat(
                      label: 'Total de sets',
                      value: stats.fold<int>(0, (sum, s) => sum + s.totalSets).toString(),
                    ),
                    _Stat(
                      label: 'Adherencia promedio',
                      value: '${(stats.fold<double>(0, (sum, s) => sum + s.averageAdherence) / stats.length * 100).round()}%',
                    ),
                    _Stat(
                      label: 'Última sesión',
                      value: sessions.isNotEmpty ? _humanize(sessions.first.date) : 'Nunca',
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Map<DateTime, int> _groupByDay(List<WorkoutSession> sessions) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
    final result = <DateTime, int>{};
    for (int i = 0; i < 7; i++) {
      final day = start.add(Duration(days: i));
      result[day] = 0;
    }
    for (final s in sessions) {
      final day = DateTime(s.date.year, s.date.month, s.date.day);
      if (day.isBefore(start) || day.isAfter(now)) continue;
      result[day] = (result[day] ?? 0) + (s.durationSeconds ~/ 60); // total minutes
    }
    return result;
  }

  BarChartData _chartData(Map<DateTime, int> daily) {
    final groups = <BarChartGroupData>[];
    final sortedDays = daily.keys.toList()..sort();
    for (int i = 0; i < sortedDays.length; i++) {
      final day = sortedDays[i];
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: (daily[day] ?? 0).toDouble(),
              color: AppColors.primary,
              width: 18,
              borderRadius: BorderRadius.circular(6),
            ),
          ],
        ),
      );
    }
    return BarChartData(
      barGroups: groups,
      borderData: FlBorderData(show: false),
      gridData: const FlGridData(show: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: true, reservedSize: 28),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (v, _) {
              final now = DateTime.now();
              final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
              final day = start.add(Duration(days: v.toInt()));
              const dayNames = ['D', 'L', 'M', 'X', 'J', 'V', 'S']; // Sunday to Saturday
              return Text(dayNames[day.weekday % 7]);
            },
          ),
        ),
      ),
    );
  }

  String _humanize(DateTime when) {
    final diff = DateTime.now().difference(when);
    if (diff.inDays >= 1) return 'hace ${diff.inDays} día(s)';
    if (diff.inHours >= 1) return 'hace ${diff.inHours} h';
    return 'hace minutos';
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.cardOrange,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Text(
          'Aún no hay datos. ¡Comienza tu primer entrenamiento!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      ),
    );
  }
}

class _InactivityBanner extends StatelessWidget {
  const _InactivityBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.cardOrangeStrong,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Row(
        children: [
          Icon(Icons.notifications_active, color: Colors.white),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Llevas más de 7 días sin entrenar. ¡Vuelve cuando puedas!',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
