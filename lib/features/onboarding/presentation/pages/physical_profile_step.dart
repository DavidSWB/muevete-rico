import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_secondarytext.dart';
import '../../../../shared/widgets/my_textinputfield.dart';
import '../../../../shared/widgets/my_titleof_textinputfield.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../profile/application/profile_providers.dart';

/// HU-1 (paso 2): primer paso del onboarding tras crear la cuenta.
/// Solo se llega aquí cuando hay `authUser` pero todavía no existe perfil.
/// Al guardar, el `currentProfileProvider` emite el nuevo documento y el
/// `AuthGate` avanza automáticamente al diagnóstico (HU-2).
class PhysicalProfileStep extends ConsumerStatefulWidget {
  const PhysicalProfileStep({super.key});

  @override
  ConsumerState<PhysicalProfileStep> createState() =>
      _PhysicalProfileStepState();
}

class _PhysicalProfileStepState extends ConsumerState<PhysicalProfileStep> {
  final _username = TextEditingController();
  final _age = TextEditingController();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  final _conditions = TextEditingController();
  String? _sex;
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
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
    final authUser = ref.read(authStateProvider).valueOrNull;
    if (authUser == null) return;

    if (_username.text.trim().isEmpty) {
      _showError('Ingresa un nombre de usuario.');
      return;
    }
    if (_sex == null) {
      _showError('Selecciona el sexo biológico.');
      return;
    }

    setState(() => _loading = true);
    final res = await ref.read(createProfileProvider)(
      uid: authUser.uid,
      username: _username.text.trim(),
      email: authUser.email,
      ageRaw: _age.text.trim(),
      sex: _sex!,
      weightRaw: _weight.text.trim(),
      heightRaw: _height.text.trim(),
      medicalConditions:
          _conditions.text.trim().isEmpty ? null : _conditions.text.trim(),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (res is Err) {
      _showError(switch (res) {
        Success() => '¡Éxito!',
        Err(failure: final f) => f.message,
      });
    }
    // En éxito no navegamos manualmente: AuthGate ve el perfil nuevo y avanza.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 100),
              const MyHeadingOne(text: 'Datos personales.'),
              const SizedBox(height: 10),
              const MySecondarytext(
                text: 'Necesitamos algunos datos para personalizar tu plan.',
              ),
              const SizedBox(height: 25),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const MyTitleofTextinputfield(text: 'Nombre de usuario'),
                  const SizedBox(height: 4),
                  MyTextInputField(
                    controller: _username,
                    hintText: 'Ej. Ana',
                    obscureText: false,
                  ),
                  const SizedBox(height: 25),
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
                        MyButton(text: 'Continuar', onTap: _submit),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
