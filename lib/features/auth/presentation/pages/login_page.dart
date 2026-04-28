import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:muevete_rico_mark_1/core/utils/result.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_button_secondarytext.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_secondarytext.dart';
import '../../../../shared/widgets/my_textinputfield.dart';
import '../../application/auth_providers.dart';
import 'signup_page.dart';

/// HU-12: Login.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() => _loading = true);
    final useCase = ref.read(signInWithEmailProvider);
    final res = await useCase(
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (res is Err) {
      final message = switch (res) {
        Success() => '¡Éxito!',
        Err(failure: final f) => f.message,
      };

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
    // Si fue éxito, AuthWrapper redirige automáticamente.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 180),
              const MyHeadingOne(text: 'Bienvenido.'),
              const SizedBox(height: 25),
              const MySecondarytext(text: 'Inicia sesión para continuar.'),
              const SizedBox(height: 25),
              MyTextInputField(
                controller: _email,
                hintText: 'Correo electrónico',
                obscureText: false,
              ),
              const SizedBox(height: 25),
              MyTextInputField(
                controller: _password,
                hintText: 'Contraseña',
                obscureText: true,
              ),
              const SizedBox(height: 30),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else
                MyButton(text: 'Ingresar', onTap: _signIn),
              const SizedBox(height: 30),
              MyButtonSecondarytext(
                text: '¿Olvidaste tu contraseña?',
                onTap: () {},
              ),
              const SizedBox(height: 20),
              MyButtonSecondarytext(
                text: 'Registrar cuenta nueva',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SignUpPage()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
