import 'package:flutter/material.dart';
import 'package:muevete_rico_mark_1/components/my_button.dart';
import 'package:muevete_rico_mark_1/components/my_heading_one.dart';
import 'package:muevete_rico_mark_1/components/my_textinputfield.dart';
import 'package:muevete_rico_mark_1/components/my_titleof_textinputfield.dart';

class MyForgotPage extends StatelessWidget {
  MyForgotPage({super.key});

  //text controllers
  final userController = TextEditingController();

  //functions
  void goToPage(){print('Ir a pagina');}

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      backgroundColor: Color(0xFFFFFFFF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 180,),
              MyHeadingOne(text: 'Recuperar contraseña..'),
              SizedBox(height: 35,),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MyTitleofTextinputfield(text: 'Usuario'),
                  SizedBox(height: 4,),
                  MyTextInputField(
                    controller: userController,
                    hintText: '...',
                    obscureText: false,
                  ),
                  SizedBox(height: 30,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      MyButton(
                        text: 'Siguiente',
                        onTap: goToPage,
                      ),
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