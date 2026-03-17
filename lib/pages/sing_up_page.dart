import 'package:flutter/material.dart';
import 'package:muevete_rico_mark_1/models/user_data_model.dart';
import 'package:muevete_rico_mark_1/pages/2nd_sing_up_page.dart';
import 'package:muevete_rico_mark_1/components/my_button.dart';
import 'package:muevete_rico_mark_1/components/my_heading_one.dart';
import 'package:muevete_rico_mark_1/components/my_secondarytext.dart';
import 'package:muevete_rico_mark_1/components/my_textinputfield.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SingUpPage extends StatelessWidget {
  SingUpPage({super.key});

  //text controllers
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPaswordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  //functions
  void goTo2ndSingUpPage(BuildContext context) async{

    if(passwordController.text != confirmPaswordController.text){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Las contraseñas no coinciden'))
      );
      return;
    }
    if (usernameController.text.isEmpty ||
      emailController.text.isEmpty ||
      passwordController.text.isEmpty ||
      confirmPaswordController.text.isEmpty){
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Todos los campos son obligatorios'))
        );
        return;
      }
    bool emailValid = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(emailController.text);
    if (!emailValid){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Correo electrónico no válido')),
      );
    return;  
    };
    
    if(passwordController.text.length < 6){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('contraseña debe tener al menos 6 caractereS')),
      );
    return;       
    }

    UserDataModel userData = UserDataModel(
      username: usernameController.text, 
      email: emailController.text, 
      password: passwordController.text
      );

    try {

      UserDataModel userData = UserDataModel(
        username: usernameController.text, 
        email: emailController.text, 
        password: '',
        );
        
      if(context.mounted){
          Navigator.push(
            context, 
            MaterialPageRoute(
              builder: (context) => SecondSingUpPage(
                userData: userData,
              ),
            )   
          );
      }   
    }
    on FirebaseAuthException catch (e) {
      String mensaje = 'Error al registrarse';
      if (e.code == 'weak-password') {
        mensaje = 'La contraseña es demasiado débil';
      } else if (e.code == 'email-already-in-use') {
        mensaje = 'El correo ya está registrado';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensaje)),
      );
    } catch (e) {
      print(e);
    }

  }


  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 180,),
              MyHeadingOne(text: 'Registro.'),
              SizedBox(height: 25,),
              MySecondarytext(text: 'Crea una cuenta nueva.'),
              SizedBox(height: 25,),
              MyTextInputField(
                controller: usernameController,
                hintText: 'Usuario',
                obscureText: false,
              ),
              SizedBox(height: 25,),             
              MyTextInputField(
                controller: emailController,
                hintText: "Correo electrónico",
                obscureText: false,
              ), 
              SizedBox(height: 25,),
              MyTextInputField(
                controller: passwordController,
                hintText: "Contraseña",
                obscureText: true,
              ), 
              SizedBox(height: 25,),
              MyTextInputField(
                controller: confirmPaswordController,
                hintText: "Confirmar contraseña",
                obscureText: true,
              ),
              SizedBox(height: 30,),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  MyButton(
                    text: 'Siguiente',
                    onTap: ()=> goTo2ndSingUpPage(context),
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