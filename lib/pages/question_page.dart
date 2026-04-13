import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:muevete_rico_mark_1/components/my_button.dart';
import 'package:muevete_rico_mark_1/components/my_heading_two.dart';
import '../models/questions_model.dart';
import '../components/my_quizbutton.dart';
import '../components/my_quizexercisepicture.dart';

class QuestionPage extends StatefulWidget {
  const QuestionPage({super.key});

  @override
  State<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage> {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final PageController _pageController = PageController();
  List<Question> questions = [];
  Map<int, int?> userAnswers = {}; 
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }
  void _showSuccessDialog() {
    // Puedes usar AwesomeDialog como en tu registro para mantener la estética
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("¡Test Finalizado!"),
        content: const Text("Tus estadísticas han sido actualizadas."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Cierra el diálogo
              Navigator.pop(context); // Vuelve a la HomePage
            },
            child: const Text("Aceptar"),
          ),
        ],
      ),
    );
  }
  
  Future<void> _loadQuestions() async {
    
    try{
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
      .collection("preguntas")
      .orderBy("order")
      .get();

      final loadedQuesions = querySnapshot.docs.map((doc){
        final data = doc.data() as Map<String, dynamic>;
        return Question.fromJson(data);
      }).toList();

    setState(() {      
      questions = loadedQuesions;
    });

    }catch(e){
      print("Error cargando preguntas: $e");
    }
  }

  void _nextPage() {
    if (_currentIndex < questions.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      return;
    }
  }

  void _previousPage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  Future <void> _sendAnswers() async{

    final user = FirebaseAuth.instance.currentUser;
    if (user==null) return;

    final String uid = user.uid;

    Map <String, List<int>> categoryScores ={};

    userAnswers.forEach((index, value){
      if (value != null){
        final question = questions[index];
        for (var category in question.categories){
          categoryScores.putIfAbsent(category, ()=> []).add(value);
        }
      }
    });

    Map<String, double> finalStats ={};
    categoryScores.forEach((category, scores){
      double average = scores.reduce((a,b) => a + b)/scores.length;
      finalStats[category] = double.parse(average.toStringAsFixed(2));
    });

    try {
      await _firestore.collection('usuarios').doc(uid).update({
        'stats': finalStats,
      });

      if (mounted) {
        _showSuccessDialog();
      }

    } catch (e) {
      print("Error al actualizar stats: $e");
    }


  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: _currentIndex > 0 
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
              onPressed: _previousPage,
            )
          : null,
        title: Text(
          "Pregunta ${_currentIndex + 1} de ${questions.length}",
          style: const TextStyle(color: Colors.black, fontSize: 16),
        ),
      ),
      body: questions.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                LinearProgressIndicator(
                  value: (_currentIndex + 1) / questions.length,
                  backgroundColor: Colors.grey[200],
                  color: const Color(0xFF48D0FE),
                  minHeight: 6,
                ),
                
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (index) => setState(() => _currentIndex = index),
                    itemCount: questions.length,
                    itemBuilder: (context, index) {
                      final q = questions[index];
                      
                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10),
                              child: MyHeadingTwo(text: q.question),
                            ),
                            MyQuizExercisePicture(imagePath: q.imagePath),
                            
                            SizedBox(height: 30),

                            // Lista de opciones
                            ...q.options.map((option) {
                              return QuizOptionButton(
                                text: option.text,
                                isSelected: userAnswers[index] == option.value,
                                onTap: () {
                                  setState(() {
                                    userAnswers[index] = option.value;
                                  });
                                },
                              );
                            }).toList(),
                            
                            SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 60, 
                                vertical: 20
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  MyButton(
                                    text: _currentIndex<questions.length-1? '>' : 'Enviar respuestas', 
                                    onTap: _currentIndex<questions.length-1? _nextPage: _sendAnswers,
                                    enabled: userAnswers[_currentIndex] != null,
                                  ),
                                ],
                              ),
                            )

                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}