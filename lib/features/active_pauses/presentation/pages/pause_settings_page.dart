import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_secondarytext.dart';
import '../../application/pause_providers.dart';
import '../../domain/entities/pause_settings.dart';

class PauseSettingsPage extends ConsumerStatefulWidget {
  const PauseSettingsPage({super.key});

  @override
  ConsumerState<PauseSettingsPage> createState() => _PauseSettingsPageState();
}

class _PauseSettingsPageState extends ConsumerState<PauseSettingsPage> {
  PauseSettings? _draft;

  @override
  Widget build(BuildContext context) {
    final asyncSettings = ref.watch(pauseSettingsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: asyncSettings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (loaded) {
          final s = _draft ??= loaded;
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MyHeadingOne(text: 'Pausas activas'),
                const SizedBox(height: 8),
                const MySecondarytext(
                  text: 'Recibe recordatorios para moverte durante tu jornada.',
                ),
                const SizedBox(height: 24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primary,
                  title: const Text('Activar recordatorios'),
                  value: s.enabled,
                  onChanged: (v) =>
                      setState(() => _draft = s.copyWith(enabled: v)),
                ),
                const Divider(),
                const SizedBox(height: 8),
                Text('Intervalo: ${s.intervalMinutes} min',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Slider(
                  activeColor: AppColors.primary,
                  min: 15,
                  max: 180,
                  divisions: 11,
                  label: '${s.intervalMinutes} min',
                  value: s.intervalMinutes.toDouble(),
                  onChanged: (v) => setState(
                      () => _draft = s.copyWith(intervalMinutes: v.round())),
                ),
                const SizedBox(height: 8),
                Text('Inicio jornada: ${s.workStartHour}:00',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Slider(
                  activeColor: AppColors.primary,
                  min: 0,
                  max: 23,
                  divisions: 23,
                  label: '${s.workStartHour}:00',
                  value: s.workStartHour.toDouble(),
                  onChanged: (v) => setState(
                      () => _draft = s.copyWith(workStartHour: v.round())),
                ),
                const SizedBox(height: 8),
                Text('Fin jornada: ${s.workEndHour}:00',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Slider(
                  activeColor: AppColors.primary,
                  min: 1,
                  max: 24,
                  divisions: 23,
                  label: '${s.workEndHour}:00',
                  value: s.workEndHour.toDouble(),
                  onChanged: (v) => setState(
                      () => _draft = s.copyWith(workEndHour: v.round())),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primary,
                  title: const Text('Silenciar fines de semana'),
                  value: s.silentWeekends,
                  onChanged: (v) =>
                      setState(() => _draft = s.copyWith(silentWeekends: v)),
                ),
                const SizedBox(height: 24),
                MyButton(
                  text: 'Guardar',
                  onTap: _save,
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _save() async {
    final s = _draft;
    if (s == null) return;
    if (s.workEndHour <= s.workStartHour) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('La hora de fin debe ser mayor a la de inicio')),
      );
      return;
    }
    final usecase = ref.read(updatePauseSettingsProvider);
    await usecase(s);
    ref.invalidate(pauseSettingsProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Configuración guardada')),
    );
    Navigator.of(context).maybePop();
  }
}
