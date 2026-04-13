class Question {
  final String question;
  final List<String> categories;
  final String imagePath;
  final List<Option> options;

  Question({
    required this.question,
    required this.categories,
    required this.imagePath,
    required this.options,
  });

  // Para convertir de Firestore/JSON a objeto Dart
  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      question: json['question'],
      categories: List<String>.from(json['categories'] ?? []),
      imagePath: json['imagePath'],
      options: (json['options'] as List)
          .map((item) => Option.fromJson(item))
          .toList(),
    );
  }
}

class Option {
  final String text;
  final int value;

  Option({required this.text, required this.value});

  factory Option.fromJson(Map<String, dynamic> json) {
    return Option(text: json['text'], value: json['value']);
  }
}