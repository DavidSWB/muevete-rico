import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home/presentation/widgets/navigation_container.dart';
import '../../onboarding/presentation/pages/physical_profile_step.dart';
import '../../onboarding/presentation/pages/pick_plan_step.dart';
import '../../diagnosis/presentation/pages/question_page.dart';
import '../../profile/application/profile_providers.dart';
import '../application/auth_providers.dart';
import 'pages/login_page.dart';

/// Decide qué pantalla mostrar según el estado de auth + perfil.
///
/// La decisión es lineal y se reevalúa automáticamente cada vez que
/// Firestore emite un nuevo `UserProfile` (via `currentProfileProvider`).
/// No usa navegación imperativa entre pantallas: cada paso completa su
/// trabajo (signup, profile, diagnóstico, plan) y el gate avanza solo.
///
/// Pasos:
///   1. No auth                          → LoginPage
///   2. Auth, sin perfil                 → PhysicalProfileStep   (HU-1)
///   3. Auth, perfil sin diagnóstico     → QuestionPage          (HU-2)
///   4. Auth, perfil sin plan            → PickPlanStep          (HU-3/17)
///   5. Auth, perfil con plan            → NavigationContainer   (home)
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authStateProvider);

    return authAsync.when(
      loading: () => const _Loading(),
      error: (_, __) => const LoginPage(),
      data: (user) {
        if (user == null) return const LoginPage();

        final profileAsync = ref.watch(currentProfileProvider);
        return profileAsync.when(
          loading: () => const _Loading(),
          error: (_, __) => const _Loading(),
          data: (profile) {
            if (profile == null) return const PhysicalProfileStep();
            if (!profile.hasDiagnosis) return const QuestionPage();
            if (!profile.hasPlan) return PickPlanStep(profile: profile);
            return const NavigationContainer();
          },
        );
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
