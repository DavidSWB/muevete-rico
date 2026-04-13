import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:muevete_rico_mark_1/components/my_button.dart';
import 'package:muevete_rico_mark_1/components/my_heading_one.dart';
import 'package:muevete_rico_mark_1/components/my_textinputfield.dart';
import 'package:muevete_rico_mark_1/components/my_titleof_textinputfield.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:muevete_rico_mark_1/models/user_data_model.dart';
import 'package:muevete_rico_mark_1/pages/home_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SecondSingUpPage extends StatefulWidget{
  final UserDataModel userData;

  const SecondSingUpPage({
    super.key, 
    required this.userData,
  });

  @override
  State<SecondSingUpPage> createState() => _SecondSingUpPageState();
}

class _SecondSingUpPageState extends State<SecondSingUpPage> {

  //text controllers
  final ageController = TextEditingController();
  final weightController = TextEditingController();
  final heightController = TextEditingController();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? selectedSex;

  Future <void> _saveUserDataAndContinue(BuildContext context) async{

    String ageStr = ageController.text.trim();
    String weightStr = weightController.text.trim();
    String heightStr = heightController.text.trim();
    if (ageStr.isEmpty || weightStr.isEmpty || heightStr.isEmpty || selectedSex == null) {
      _showErrorDialog(context, 'Por favor, completa todos los campos.');
      return;
    }

    int? age = int.tryParse(ageStr);
    double? weight = double.tryParse(weightStr);
    double? height = double.tryParse(heightStr);

    if (age == null || weight == null || height == null) {
      _showErrorDialog(context, 'Por favor, ingresa valores numéricos válidos.');
      return;
    }
    try{

      UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: widget.userData.email,
        password: widget.userData.password,
      );

      String uid = userCredential.user!.uid;

      Map<String, dynamic> initialStats ={
        'ankle': 0.0,
        'knee': 0.0,
        'hip': 0.0,
        'shoulder': 0.0,
      };

      Map<String, dynamic> userMap = {
        'username': widget.userData.username,
        'email': widget.userData.email,
        'age': age,
        'sex': selectedSex,
        'weight': weight,
        'height': height,
        'createdAt': FieldValue.serverTimestamp(),
        'stats': initialStats,
      };

      WriteBatch batch = _firestore.batch();

      DocumentReference userRef = _firestore.collection('usuarios').doc(uid);
      batch.set(userRef, userMap);

      DocumentReference historyRef = userRef.collection('historia').doc('registro_inicial');
      batch.set(historyRef, 
      {
        'uid': uid,
        'fecha_creacion': FieldValue.serverTimestamp(),
        'logs': {}
      });

      await batch.commit();
      
      await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(uid)
        .set(userMap);

      if(context.mounted){
        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.rightSlide,
          title: '¡Listo!',
          desc: 'Tu cuenta ha sido creada correctamente.',
          btnOkText: 'Continuar',
          btnOkOnPress: () {
            Navigator.pushAndRemoveUntil(
              context, 
              MaterialPageRoute(builder: (context) => MyHomePage()),
              (route) => false
            );
          },
        ).show();
      }

    } catch(e){
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar los datos: $e'))
      );
    }
  }
  void _showErrorDialog(BuildContext context, String message) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.scale,
      title: 'Campos incompletos',
      desc: message,
      btnOkColor: Colors.red,
      btnOkOnPress: () {},
    ).show();
  } 

  @override
  void dispose(){
    ageController.dispose();
    weightController.dispose();
    heightController.dispose();
    super.dispose();    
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
              MyHeadingOne(text: 'Datos Personales.'),
              SizedBox(height: 35,),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MyTitleofTextinputfield(text: 'Edad'),
                  SizedBox(height: 4,),
                  MyTextInputField(
                    controller: ageController,
                    hintText: '30...',
                    obscureText: false,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  SizedBox(height: 25,),
                  MyTitleofTextinputfield(text: 'Sexo biologico'),
                  SizedBox(height: 4,),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25.0),
                    child: DropdownButtonFormField(
                      value: selectedSex,
                      hint: const Text('Elegir'),
                      items: const [
                        DropdownMenuItem(value: 'M', child: Text('Masculino')),
                        DropdownMenuItem(value: 'F', child: Text('Femenino')),
                      ], 
                      onChanged: (value){
                        setState(() {
                          selectedSex = value;
                        });
                      },
                      decoration: InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blueAccent)
                        )
                      ),
                      ),
                  ),
                    
                  SizedBox(height: 25,),
                  MyTitleofTextinputfield(text: 'Peso (Kg)'),
                  SizedBox(height: 4,),
                  MyTextInputField(
                    controller: weightController,
                    hintText: "60...",
                    obscureText: false,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],                   
                  ),
                  SizedBox(height: 25,),
                  MyTitleofTextinputfield(text: 'Estatura (cm)'),
                  SizedBox(height: 4,),
                  MyTextInputField(
                    controller: heightController,
                    hintText: "160...",
                    obscureText: false,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],             
                  ),
                  SizedBox(height: 30,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      MyButton(
                        text: 'Siguiente',
                        onTap: ()=> _saveUserDataAndContinue(context),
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