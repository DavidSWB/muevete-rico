import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:muevete_rico_mark_1/components/my_button.dart';
import 'package:muevete_rico_mark_1/components/my_button_secondarytext.dart';
import 'package:muevete_rico_mark_1/components/my_heading_one.dart';
import 'package:muevete_rico_mark_1/components/my_secondarytext.dart';
import 'package:muevete_rico_mark_1/components/my_textinputfield.dart';
import 'package:muevete_rico_mark_1/pages/home_page.dart';
import 'package:muevete_rico_mark_1/pages/my_forgot_page.dart';
import 'package:muevete_rico_mark_1/pages/sing_up_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> signUserIn(BuildContext context) async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MyHomePage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String mensaje = 'Error al iniciar sesión';
      if (e.code == 'user-not-found') {
        mensaje = 'No existe usuario con ese correo';
      } else if (e.code == 'wrong-password') {
        mensaje = 'Contraseña incorrecta';
      } else if (e.code == 'invalid-email') {
        mensaje = 'Correo no válido';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensaje)),
      );
    } catch (e) {
      print(e);
    } finally {
      if (context.mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 180),
              MyHeadingOne(text: 'Bienvenido.'),
              SizedBox(height: 25),
              MySecondarytext(text: 'Inicia sesión para continuar.'),
              SizedBox(height: 25),
              MyTextInputField(
                controller: emailController,
                hintText: 'Correo electrónico',
                obscureText: false,
              ),
              SizedBox(height: 25),
              MyTextInputField(
                controller: passwordController,
                hintText: "Contraseña",
                obscureText: true,
              ),
              SizedBox(height: 30),
              _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : MyButton(
                      text: 'Ingresar',
                      onTap: () => signUserIn(context),
                    ),
              SizedBox(height: 30),
              MyButtonSecondarytext(
                text: '¿Olvidaste tu contraseña?',
                onTap: () => goToPage(context, MyForgotPage()),
              ),
              SizedBox(height: 20),
              MyButtonSecondarytext(
                text: 'Registrar cuenta nueva',
                onTap: () => goToPage(context, SingUpPage()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void goToPage(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }
}