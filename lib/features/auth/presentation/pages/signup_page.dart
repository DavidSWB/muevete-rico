import 'package:flutter/material.dart';

import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_secondarytext.dart';
import '../../../../shared/widgets/my_textinputfield.dart';
import 'signup_physical_page.dart';

/// HU-1 paso 1: datos de cuenta. Las validaciones de negocio viven en el
/// use case `SignUpWithEmail`; acá sólo recogemos input.
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _next() {
    if (_password.text != _confirm.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden')),
      );
      return;
    }
    if (_username.text.isEmpty ||
        _email.text.isEmpty ||
        _password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todos los campos son obligatorios')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SignUpPhysicalPage(
          username: _username.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          confirmPassword: _confirm.text,
        ),
      ),
    );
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
                controller: _username,
                hintText: 'Usuario',
                obscureText: false,
              ),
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
                  MyButton(text: 'Siguiente', onTap: _next),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
