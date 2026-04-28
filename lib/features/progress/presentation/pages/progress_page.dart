import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart' as du;
import '../../../../shared/widgets/my_heading_one.dart';
import '../../application/progress_providers.dart';
import '../../domain/entities/training_session.dart';

/// HU-4: visualización de progreso con gráfico de barras semanal.
class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyStreamProvider);
    final inactive = ref.watch(checkInactivityProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: history.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (sessions) {
            if (sessions.isEmpty) {
              return const _EmptyState();
            }
            final weekly = _groupByWeekday(sessions);
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 20),
                const MyHeadingOne(text: 'Tu progreso'),
                const SizedBox(height: 20),
                if (inactive(sessions)) const _InactivityBanner(),
                const SizedBox(height: 16),
                Container(
                  height: 240,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBlue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: BarChart(_chartData(weekly)),
                ),
                const SizedBox(height: 20),
                _Stat(
                  label: 'Total de entrenamientos',
                  value: sessions.length.toString(),
                ),
                _Stat(
                  label: 'Minutos activos',
                  value: sessions
                      .fold<int>(0, (a, s) => a + s.durationMinutes)
                      .toString(),
                ),
                _Stat(
                  label: 'Última sesión',
                  value: _humanize(sessions.first.completedAt),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Map<int, int> _groupByWeekday(List<TrainingSession> sessions) {
    final start = du.startOfWeek(DateTime.now());
    final result = <int, int>{for (var i = 1; i <= 7; i++) i: 0};
    for (final s in sessions) {
      if (s.completedAt.isBefore(start)) continue;
      result[s.completedAt.weekday] =
          (result[s.completedAt.weekday] ?? 0) + s.durationMinutes;
    }
    return result;
  }

  BarChartData _chartData(Map<int, int> weekly) {
    final groups = <BarChartGroupData>[];
    for (var i = 1; i <= 7; i++) {
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: (weekly[i] ?? 0).toDouble(),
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
              const labels = ['', 'L', 'M', 'X', 'J', 'V', 'S', 'D'];
              final idx = v.toInt();
              return Text(idx >= 1 && idx <= 7 ? labels[idx] : '');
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
