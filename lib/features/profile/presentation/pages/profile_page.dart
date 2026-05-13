import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_button_secondarytext.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../diagnosis/presentation/pages/question_page.dart';
import '../../../plan_customization/presentation/pages/customize_plan_page.dart';
import '../../application/profile_providers.dart';
import 'edit_profile_page.dart';

/// Pantalla de perfil. Muestra nivel + stats, y accesos a:
///  - HU-2  : retomar/rehacer el test de diagnóstico
///  - HU-6  : editar datos físicos
///  - HU-17 : personalizar plan
///  - logout
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentProfileProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: profileAsync.when(
          data: (profile) {
            if (profile == null) {
              return const Center(child: Text('Sin perfil'));
            }
            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  MyHeadingOne(text: profile.username),
                  const SizedBox(height: 8),
                  Text(profile.email,
                      style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 30),
                  _StatsGrid(stats: profile.stats, level: profile.level),
                  const SizedBox(height: 30),
                  MyButton(
                    text: 'Realizar test',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const QuestionPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  MyButtonSecondarytext(
                    text: 'Editar perfil',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfilePage(profile: profile),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  MyButtonSecondarytext(
                    text: 'Personalizar plan',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CustomizePlanPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  MyButtonSecondarytext(
                    text: 'Cerrar sesión',
                    // AuthGate detecta el cambio de auth state y reemplaza
                    // la pantalla raíz por LoginPage — sin navegación manual.
                    onTap: () => ref.read(signOutProvider)(),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats, required this.level});
  final Map<String, double> stats;
  final String level;

  @override
  Widget build(BuildContext context) {
    final entries = stats.entries.toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.cardBlue,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nivel actual',
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 4),
                Text(
                  level.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: entries
                .map(
                  (e) => Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.cardOrange,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_label(e.key),
                            style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text(
                          e.value.toStringAsFixed(2),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  String _label(String key) {
    switch (key) {
      case 'ankle':
        return 'Tobillo';
      case 'knee':
        return 'Rodilla';
      case 'hip':
        return 'Cadera';
      case 'shoulder':
        return 'Hombro';
      default:
        return key;
    }
  }
}
