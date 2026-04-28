import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_textinputfield.dart';
import '../../../../shared/widgets/my_titleof_textinputfield.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/auth_providers.dart';

/// HU-1 paso 2: perfil físico inicial. Coordina dos use cases:
/// `SignUpWithEmail` (auth) y `CreateProfile` (perfil).
class SignUpPhysicalPage extends ConsumerStatefulWidget {
  const SignUpPhysicalPage({
    super.key,
    required this.username,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });

  final String username;
  final String email;
  final String password;
  final String confirmPassword;

  @override
  ConsumerState<SignUpPhysicalPage> createState() => _State();
}

class _State extends ConsumerState<SignUpPhysicalPage> {
  final _age = TextEditingController();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  final _conditions = TextEditingController();
  String? _sex;
  bool _loading = false;

  @override
  void dispose() {
    _age.dispose();
    _weight.dispose();
    _height.dispose();
    _conditions.dispose();
    super.dispose();
  }

  void _showError(String msg) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.scale,
      title: 'Datos incorrectos',
      desc: msg,
      btnOkColor: Colors.red,
      btnOkOnPress: () {},
    ).show();
  }

  Future<void> _submit() async {
    if (_sex == null) {
      _showError('Selecciona el sexo biológico.');
      return;
    }
    setState(() => _loading = true);

    final signUp = ref.read(signUpWithEmailProvider);
    final create = ref.read(createProfileProvider);

    final authRes = await signUp(
      username: widget.username,
      email: widget.email,
      password: widget.password,
      confirmPassword: widget.confirmPassword,
    );

    if (authRes is Err) {
      if (!mounted) return;
      setState(() => _loading = false);
      final message = switch (authRes) {
        Success() => '¡Éxito!',
        Err(failure: final f) => f.message,
      };

      _showError(message);
      return;
    }

    final user = (authRes as Success).value;
    final profileRes = await create(
      uid: user.uid,
      username: widget.username,
      email: widget.email,
      ageRaw: _age.text.trim(),
      sex: _sex!,
      weightRaw: _weight.text.trim(),
      heightRaw: _height.text.trim(),
      medicalConditions:
          _conditions.text.trim().isEmpty ? null : _conditions.text.trim(),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (profileRes is Err) {
      final message = switch (profileRes) {
        Success() => '¡Éxito!',
        Err(failure: final f) => f.message,
      };

      _showError(message);
      
      return;
    }

    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.rightSlide,
      title: '¡Listo!',
      desc: 'Tu cuenta ha sido creada correctamente.',
      btnOkText: 'Continuar',
      btnOkOnPress: () {
        // AuthWrapper redirige al ver el cambio de auth state.
        Navigator.popUntil(context, (r) => r.isFirst);
      },
    ).show();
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
              const MyHeadingOne(text: 'Datos Personales.'),
              const SizedBox(height: 35),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const MyTitleofTextinputfield(text: 'Edad'),
                  const SizedBox(height: 4),
                  MyTextInputField(
                    controller: _age,
                    hintText: '30...',
                    obscureText: false,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 25),
                  const MyTitleofTextinputfield(text: 'Sexo biológico'),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25.0),
                    child: DropdownButtonFormField<String>(
                      initialValue: _sex,
                      hint: const Text('Elegir'),
                      items: const [
                        DropdownMenuItem(value: 'M', child: Text('Masculino')),
                        DropdownMenuItem(value: 'F', child: Text('Femenino')),
                      ],
                      onChanged: (v) => setState(() => _sex = v),
                      decoration: const InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blueAccent),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  const MyTitleofTextinputfield(text: 'Peso (Kg)'),
                  const SizedBox(height: 4),
                  MyTextInputField(
                    controller: _weight,
                    hintText: '60...',
                    obscureText: false,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 25),
                  const MyTitleofTextinputfield(text: 'Estatura (cm)'),
                  const SizedBox(height: 4),
                  MyTextInputField(
                    controller: _height,
                    hintText: '160...',
                    obscureText: false,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 25),
                  const MyTitleofTextinputfield(
                    text: 'Condiciones médicas (opcional)',
                  ),
                  const SizedBox(height: 4),
                  MyTextInputField(
                    controller: _conditions,
                    hintText: 'Ej. asma, lesión de rodilla...',
                    obscureText: false,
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
            ],
          ),
        ),
      ),
    );
  }
}
