import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/result.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_secondarytext.dart';
import '../../../daily_training/application/training_providers.dart';
import '../../../plan_customization/application/plan_providers.dart';
import '../../../plan_customization/domain/entities/training_plan.dart';
import '../../../profile/application/profile_providers.dart';
import '../../../profile/domain/entities/user_profile.dart';

/// HU-3 + HU-17: tras el diagnóstico, se asigna un plan recomendado y se
/// deja al usuario personalizar (frecuencia, día y enfoque).
///
/// El plan se elige a partir del `level` del perfil. Cuando se guarda, además
/// de persistir la personalización (`users/{uid}/plan/actual`), se actualiza
/// el perfil con `activePlanId`/`planStartDate`/`currentWeek` para que el
/// AuthGate avance al home.
class PickPlanStep extends ConsumerStatefulWidget {
  const PickPlanStep({super.key, required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<PickPlanStep> createState() => _PickPlanStepState();
}

class _PickPlanStepState extends ConsumerState<PickPlanStep> {
  static const _focuses = ['cardio', 'fuerza', 'movilidad', 'mixto'];
  static const _dayLabels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  late TrainingPlan _draft = TrainingPlan.defaultsFor(
    widget.profile.uid,
    _recommendedPlanId(widget.profile.level),
  );
  bool _saving = false;

  /// Mapea el nivel calculado en el diagnóstico a un planId existente en la
  /// colección `plans/`. Si más adelante se agregan planes, basta con
  /// actualizar este map.
  static String _recommendedPlanId(String level) {
    switch (level) {
      case 'basico':
        return 'plan_2d_fullbody';
      case 'intermedio':
      case 'avanzado':
        return 'plan_3d_lower_upper_full';
      default:
        return 'plan_2d_fullbody';
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);

    // 1. Persistir la personalización (TrainingPlan).
    final res = await ref.read(customizePlanProvider).call(_draft);
    if (!mounted) return;
    if (res is Err) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(switch (res) {
          Success() => '',
          Err(failure: final f) => f.message,
        })),
      );
      return;
    }

    // 2. Activar el plan en el perfil → AuthGate avanza al home.
    await ref.read(profileRepositoryProvider).updateProfile(
          widget.profile.copyWith(
            activePlanId: _draft.programId,
            planStartDate: DateTime.now(),
            currentWeek: 1,
          ),
        );

    // Pre-cargar el entrenamiento de hoy para que el home no muestre vacío.
    ref.invalidate(todayWorkoutProvider);

    if (!mounted) return;
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              const MyHeadingOne(text: 'Tu plan'),
              const SizedBox(height: 8),
              MySecondarytext(
                text:
                    'Nivel detectado: ${widget.profile.level}. Recomendamos: ${_draft.programId}.',
              ),
              const SizedBox(height: 24),
              Text(
                'Días por semana: ${_draft.daysPerWeek}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Slider(
                activeColor: AppColors.primary,
                min: 2,
                max: 3,
                divisions: 1,
                label: '${_draft.daysPerWeek}',
                value: _draft.daysPerWeek.toDouble(),
                onChanged: (v) {
                  final n = v.round();
                  final days = List<int>.from(_draft.weekdays)..sort();
                  while (days.length > n) {
                    days.removeLast();
                  }
                  while (days.length < n) {
                    final next = List.generate(7, (i) => i + 1)
                        .firstWhere((d) => !days.contains(d), orElse: () => 1);
                    days.add(next);
                  }
                  setState(() {
                    _draft = _draft.copyWith(
                      daysPerWeek: n,
                      weekdays: days..sort(),
                      programId: TrainingPlan.programIdForDays(n),
                    );
                  });
                },
              ),
              const SizedBox(height: 12),
              const Text(
                'Selecciona los días',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: List.generate(7, (i) {
                  final day = i + 1;
                  final selected = _draft.weekdays.contains(day);
                  return ChoiceChip(
                    label: Text(_dayLabels[i]),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Colors.black,
                    ),
                    onSelected: (_) {
                      final next = List<int>.from(_draft.weekdays);
                      if (selected) {
                        if (next.length <= 2) return;
                        next.remove(day);
                      } else {
                        if (next.length >= 3) return;
                        next.add(day);
                      }
                      next.sort();
                      setState(() {
                        _draft = _draft.copyWith(
                          weekdays: next,
                          daysPerWeek: next.length,
                          programId: TrainingPlan.programIdForDays(next.length),
                        );
                      });
                    },
                  );
                }),
              ),
              const SizedBox(height: 20),
              Text(
                'Minutos por sesión: ${_draft.minutesPerSession}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Slider(
                activeColor: AppColors.primary,
                min: 10,
                max: 120,
                divisions: 22,
                label: '${_draft.minutesPerSession} min',
                value: _draft.minutesPerSession.toDouble(),
                onChanged: (v) => setState(
                  () => _draft = _draft.copyWith(minutesPerSession: v.round()),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Enfoque',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _focuses.map((f) {
                  final selected = _draft.focus == f;
                  return ChoiceChip(
                    label: Text(f),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Colors.black,
                    ),
                    onSelected: (_) =>
                        setState(() => _draft = _draft.copyWith(focus: f)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              MyButton(
                text: _saving ? 'Guardando...' : 'Activar plan',
                onTap: _saving ? null : _save,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
