class Question {
  const Question({
    required this.id,
    required this.text,
    required this.categories,
    required this.imagePath,
    required this.options,
    required this.order,
  });

  final String id;
  final String text;
  final List<String> categories;
  final String imagePath;
  final List<QuestionOption> options;
  final int order;
}

class QuestionOption {
  const QuestionOption({required this.text, required this.value});
  final String text;
  final int value;
}
