/// Resultado de un diagnóstico físico.
class DiagnosisResult {
  const DiagnosisResult({required this.stats, required this.takenAt});

  final Map<String, double> stats;
  final DateTime takenAt;

  /// HU-3: deriva el nivel global a partir del promedio de stats.
  String get level {
    if (stats.isEmpty) return 'sin_diagnostico';
    final avg = stats.values.fold<double>(0, (a, b) => a + b) / stats.length;
    if (avg < 2.5) return 'basico';
    if (avg < 4.0) return 'intermedio';
    return 'avanzado';
  }
}

/// Estado intermedio para soportar reanudación de prueba (HU-2 CA-2).
class DiagnosisProgress {
  const DiagnosisProgress({required this.answers, required this.updatedAt});
  final Map<int, int> answers;
  final DateTime updatedAt;
}
