/// Programa de entrenamiento general recomendado según nivel.
class Program {
  const Program({
    required this.id,
    required this.name,
    required this.level,
    required this.description,
    required this.routineIds,
  });

  final String id;
  final String name;
  final String level; // basico | intermedio | avanzado
  final String description;
  final List<String> routineIds;
}
