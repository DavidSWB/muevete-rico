import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_secondarytext.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/plan_providers.dart';
import '../../domain/entities/training_plan.dart';

/// HU-17 CA-3: acceso a "Personalizar plan" desde Settings/Perfil.
///
/// Se asume que el usuario ya tiene un plan activo (entró al onboarding).
/// Esta pantalla solo edita la configuración personal (días, minutos,
/// enfoque); no cambia `activePlanId` ni `planStartDate` en el perfil —
/// eso solo ocurre tras un nuevo diagnóstico.
class CustomizePlanPage extends ConsumerStatefulWidget {
  const CustomizePlanPage({super.key});

  @override
  ConsumerState<CustomizePlanPage> createState() => _CustomizePlanPageState();
}

class _CustomizePlanPageState extends ConsumerState<CustomizePlanPage> {
  TrainingPlan? _draft;
  bool _saving = false;

  static const _focuses = ['cardio', 'fuerza', 'movilidad', 'mixto'];
  static const _dayLabels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider).valueOrNull;
    final asyncPlan = ref.watch(currentPlanProvider);

    if (auth == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: asyncPlan.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (existing) {
          final plan = _draft ??= _normalizePlan(
            existing ?? TrainingPlan.defaultsFor(auth.uid, TrainingPlan.programIdForDays(3)),
          );
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MyHeadingOne(text: 'Personaliza tu plan'),
                const SizedBox(height: 8),
                MySecondarytext(
                  text: 'Plan activo: ${plan.programId.isEmpty ? '—' : plan.programId}',
                ),
                const SizedBox(height: 24),
                Text(
                  'Días por semana: ${plan.daysPerWeek}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Slider(
                  activeColor: AppColors.primary,
                  min: 2,
                  max: 3,
                  divisions: 1,
                  label: '${plan.daysPerWeek}',
                  value: plan.daysPerWeek.toDouble(),
                  onChanged: (v) {
                    final n = v.round();
                    final days = List<int>.from(plan.weekdays)..sort();
                    while (days.length > n) {
                      days.removeLast();
                    }
                    while (days.length < n) {
                      final next = List.generate(7, (i) => i + 1)
                          .firstWhere((d) => !days.contains(d), orElse: () => 1);
                      days.add(next);
                    }
                    setState(() => _draft = plan.copyWith(
                          daysPerWeek: n,
                          weekdays: days..sort(),
                          programId: TrainingPlan.programIdForDays(n),
                        ));
                  },
                ),
                const SizedBox(height: 12),
                const Text('Selecciona los días',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: List.generate(7, (i) {
                    final day = i + 1;
                    final selected = plan.weekdays.contains(day);
                    return ChoiceChip(
                      label: Text(_dayLabels[i]),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                          color: selected ? Colors.white : Colors.black),
                      onSelected: (_) {
                        final next = List<int>.from(plan.weekdays);
                        if (selected) {
                          if (next.length <= 2) return;
                          next.remove(day);
                        } else {
                          if (next.length >= 3) return;
                          next.add(day);
                        }
                        next.sort();
                        setState(() => _draft = plan.copyWith(
                              weekdays: next,
                              daysPerWeek: next.length,
                              programId: TrainingPlan.programIdForDays(next.length),
                            ));
                      },
                    );
                  }),
                ),
                const SizedBox(height: 20),
                Text(
                  'Minutos por sesión: ${plan.minutesPerSession}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Slider(
                  activeColor: AppColors.primary,
                  min: 10,
                  max: 120,
                  divisions: 22,
                  label: '${plan.minutesPerSession} min',
                  value: plan.minutesPerSession.toDouble(),
                  onChanged: (v) => setState(() =>
                      _draft = plan.copyWith(minutesPerSession: v.round())),
                ),
                const SizedBox(height: 12),
                const Text('Enfoque',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _focuses.map((f) {
                    final selected = plan.focus == f;
                    return ChoiceChip(
                      label: Text(f),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                          color: selected ? Colors.white : Colors.black),
                      onSelected: (_) =>
                          setState(() => _draft = plan.copyWith(focus: f)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
                MyButton(
                  text: _saving ? 'Guardando...' : 'Guardar cambios',
                  onTap: _saving ? null : _save,
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  TrainingPlan _normalizePlan(TrainingPlan plan) {
    final days = plan.daysPerWeek.clamp(2, 3);
    final weekdays = List<int>.from(plan.weekdays)..sort();
    while (weekdays.length > days) {
      weekdays.removeLast();
    }
    while (weekdays.length < days) {
      final next = List.generate(7, (i) => i + 1)
          .firstWhere((d) => !weekdays.contains(d), orElse: () => 1);
      weekdays.add(next);
    }
    weekdays.sort();
    return plan.copyWith(
      daysPerWeek: days,
      weekdays: weekdays,
      programId: TrainingPlan.programIdForDays(days),
    );
  }

  Future<void> _save() async {
    final p = _draft;
    if (p == null) return;
    setState(() => _saving = true);
    final res = await ref.read(customizePlanProvider).call(p);
    if (!mounted) return;

    if (res is Success) {
      final profile = ref.read(currentProfileProvider).valueOrNull;
      if (profile != null && profile.activePlanId != p.programId) {
        await ref.read(profileRepositoryProvider).updateProfile(
              profile.copyWith(activePlanId: p.programId),
            );
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Plan guardado')),
      );
      Navigator.of(context).maybePop();
      return;
    }

    setState(() => _saving = false);
    if (res case Err(failure: final f)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message)),
      );
    }
  }
}
