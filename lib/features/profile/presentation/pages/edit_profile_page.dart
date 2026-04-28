import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_heading_one.dart';
import '../../../../shared/widgets/my_textinputfield.dart';
import '../../../../shared/widgets/my_titleof_textinputfield.dart';
import '../../application/profile_providers.dart';
import '../../domain/entities/user_profile.dart';

/// HU-6: edición y actualización del perfil físico.
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key, required this.profile});
  final UserProfile profile;

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  late final TextEditingController _age;
  late final TextEditingController _weight;
  late final TextEditingController _height;
  late final TextEditingController _conditions;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _age = TextEditingController(text: widget.profile.age.toString());
    _weight = TextEditingController(
      text: widget.profile.weight.toStringAsFixed(0),
    );
    _height = TextEditingController(
      text: widget.profile.height.toStringAsFixed(0),
    );
    _conditions = TextEditingController(
      text: widget.profile.medicalConditions ?? '',
    );
  }

  @override
  void dispose() {
    _age.dispose();
    _weight.dispose();
    _height.dispose();
    _conditions.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final useCase = ref.read(updateProfileProvider);
    final res = await useCase(
      current: widget.profile,
      ageRaw: _age.text.trim(),
      weightRaw: _weight.text.trim(),
      heightRaw: _height.text.trim(),
      medicalConditions:
          _conditions.text.trim().isEmpty ? null : _conditions.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);

    if (res is Err) {
      final message = switch (res) {
        Success() => '¡Éxito!',
        Err(failure: final f) => f.message,
      };

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil actualizado')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 40),
              const MyHeadingOne(text: 'Mi perfil.'),
              const SizedBox(height: 35),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const MyTitleofTextinputfield(text: 'Edad'),
                  const SizedBox(height: 4),
                  MyTextInputField(
                    controller: _age,
                    hintText: 'Edad',
                    obscureText: false,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 25),
                  const MyTitleofTextinputfield(text: 'Peso (kg)'),
                  const SizedBox(height: 4),
                  MyTextInputField(
                    controller: _weight,
                    hintText: 'Peso',
                    obscureText: false,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 25),
                  const MyTitleofTextinputfield(text: 'Estatura (cm)'),
                  const SizedBox(height: 4),
                  MyTextInputField(
                    controller: _height,
                    hintText: 'Estatura',
                    obscureText: false,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 25),
                  const MyTitleofTextinputfield(text: 'Condiciones médicas'),
                  const SizedBox(height: 4),
                  MyTextInputField(
                    controller: _conditions,
                    hintText: 'Opcional',
                    obscureText: false,
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (_saving)
                        const Padding(
                          padding: EdgeInsets.only(right: 25),
                          child: CircularProgressIndicator(),
                        )
                      else
                        MyButton(text: 'Guardar', onTap: _save),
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
