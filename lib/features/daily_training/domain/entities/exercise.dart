/// Ejercicio individual dentro de una rutina diaria.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.durationSeconds,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String description;
  final int durationSeconds;
  final String imageUrl;
}
