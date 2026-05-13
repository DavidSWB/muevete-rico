import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/my_button.dart';
import '../../../../shared/widgets/my_heading_two.dart';
import '../../../../shared/widgets/my_quizbutton.dart';
import '../../../../shared/widgets/my_quizexercisepicture.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/diagnosis_providers.dart';
import '../../domain/entities/question.dart';

/// HU-2: pruebas guiadas de movilidad/fuerza, con guardado parcial y
/// reanudación. Al enviar, dispara `SubmitDiagnosis` que recalcula stats
/// y nivel del perfil.
class QuestionPage extends ConsumerStatefulWidget {
  const QuestionPage({super.key});

  @override
  ConsumerState<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends ConsumerState<QuestionPage> {
  final _pageController = PageController();
  List<Question> _questions = const [];
  final Map<int, int> _answers = {};
  int _currentIndex = 0;
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      // Capturar referencias de Riverpod inmediatamente
      final authState = ref.read(authStateProvider);
      final getQuestionsUseCase = ref.read(getQuestionsProvider);
      final loadPartialUseCase = ref.read(loadPartialProgressProvider);
      
      final auth = authState.valueOrNull;
      final questions = await getQuestionsUseCase.call();

      var resumed = <int, int>{};
      if (auth != null) {
        final partial = await loadPartialUseCase.call(auth.uid);
        if (partial != null && partial.answers.isNotEmpty) {
          resumed = Map<int, int>.from(partial.answers);
          if (mounted) _showResumeBanner(partial.answers.length);
        }
      }

      if (!mounted) return;
      setState(() {
        _questions = questions;
        _answers
          ..clear()
          ..addAll(resumed);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      debugPrint('❌ Error bootstrapping QuestionPage: $e');
      setState(() => _loading = false);
    }
  }

  void _showResumeBanner(int count) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reanudando prueba ($count respuestas)')),
      );
    });
  }

  Future<void> _persistPartial() async {
    final auth = ref.read(authStateProvider).valueOrNull;
    if (auth == null) return;
    await ref
        .read(savePartialProgressProvider)
        .call(auth.uid, Map<int, int>.from(_answers));
  }

  void _nextPage() {
    _persistPartial();
    if (_currentIndex < _questions.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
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

  Future<void> _submit() async {
    final auth = ref.read(authStateProvider).valueOrNull;
    if (auth == null) return;

    setState(() => _submitting = true);
    await ref.read(submitDiagnosisProvider).call(
          uid: auth.uid,
          questions: _questions,
          answers: _answers,
        );
    if (!mounted) return;
    setState(() => _submitting = false);

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('¡Test finalizado!'),
        content: const Text('Tus estadísticas han sido actualizadas.'),
        actions: [
          TextButton(
            onPressed: () {
              // Cierra el diálogo; si la pantalla viene pushada (acceso
              // desde Profile), también cierra QuestionPage. En el flow de
              // onboarding QuestionPage es la raíz y el AuthGate avanza
              // solo al ver los nuevos stats en el perfil.
              Navigator.of(dialogCtx).pop();
              Navigator.of(context).maybePop();
            },
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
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
                icon: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.black),
                onPressed: _previousPage,
              )
            : null,
        title: Text(
          _questions.isEmpty
              ? 'Cargando...'
              : 'Pregunta ${_currentIndex + 1} de ${_questions.length}',
          style: const TextStyle(color: Colors.black, fontSize: 16),
        ),
      ),
      body: _loading || _questions.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  backgroundColor: Colors.grey[200],
                  color: AppColors.primary,
                  minHeight: 6,
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (i) => setState(() => _currentIndex = i),
                    itemCount: _questions.length,
                    itemBuilder: (context, index) {
                      final q = _questions[index];
                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 25.0,
                                vertical: 10,
                              ),
                              child: MyHeadingTwo(text: q.text),
                            ),
                            MyQuizExercisePicture(imagePath: q.imagePath),
                            const SizedBox(height: 30),
                            ...q.options.map(
                              (option) => QuizOptionButton(
                                text: option.text,
                                isSelected: _answers[index] == option.value,
                                onTap: () => setState(
                                  () => _answers[index] = option.value,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 60,
                                vertical: 20,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  if (_submitting)
                                    const CircularProgressIndicator()
                                  else
                                    MyButton(
                                      text: _currentIndex <
                                              _questions.length - 1
                                          ? '>'
                                          : 'Enviar respuestas',
                                      onTap: _currentIndex <
                                              _questions.length - 1
                                          ? _nextPage
                                          : _submit,
                                      enabled:
                                          _answers[_currentIndex] != null,
                                    ),
                                ],
                              ),
                            ),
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
