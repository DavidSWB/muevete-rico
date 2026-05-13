import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_secondarytext.dart';
import '../../../../shared/widgets/my_textinputfield.dart';
import '../../application/auth_providers.dart';

/// HU-1 / HU-12: crea la cuenta Firebase. Una vez `SignUpWithEmail`
/// retorna OK, Firebase emite el nuevo `authState` y el `AuthGate` cambia
/// la pantalla raíz a `PhysicalProfileStep` (paso 2 del registro).
///
/// Esta pantalla está pushada sobre `LoginPage`. Tras el signup hacemos
/// `pop()` para que el Navigator vuelva a la raíz, que ahora muestra el
/// onboarding.
class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    final res = await ref.read(signUpWithEmailProvider)(
      email: _email.text.trim(),
      password: _password.text,
      confirmPassword: _confirm.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (res is Err) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(switch (res) {
          Success() => '',
          Err(failure: final f) => f.message,
        })),
      );
      return;
    }

    // Auth state cambió. Volver al root para que AuthGate decida la
    // siguiente pantalla (PhysicalProfileStep).
    if (mounted) Navigator.of(context).maybePop();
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
              const MyHeadingOne(text: 'Registro.'),
              const SizedBox(height: 25),
              const MySecondarytext(text: 'Crea una cuenta nueva.'),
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
              const SizedBox(height: 25),
              MyTextInputField(
                controller: _confirm,
                hintText: 'Confirmar contraseña',
                obscureText: true,
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.only(right: 25),
                      child: CircularProgressIndicator(),
                    )
                  else
                    MyButton(text: 'Crear cuenta', onTap: _submit),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
