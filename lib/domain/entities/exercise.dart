import 'exercise_variant.dart';

/// Domain entity for Exercise, aligned with Firestore 'exercises' collection.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    this.durationSeconds,
    required this.imageUrl,
    required this.type,
    required this.variants,
    required this.targets,
  });

  final String id;
  final Map<String, String> name;
  final Map<String, String> description;
  final int? durationSeconds;
  final String imageUrl;
  final String type;
  final List<ExerciseVariant> variants;
  final List<String> targets;

  factory Exercise.fromJson(Map<String, dynamic> json) {
    final variants = _parseVariants(json['variants']);
    final firstVariant = variants.isNotEmpty ? variants[0] : null;

    return Exercise(
      id: _safeString(json['exerciseId']),
      name: firstVariant?.name ?? _safeStringMap(json['name']),
      description: firstVariant?.description ?? _safeStringMap(json['description']),
      durationSeconds: _safeInt(json['durationSeconds']) > 0
          ? _safeInt(json['durationSeconds'])
          : null,
      imageUrl: firstVariant?.visualPath.isNotEmpty == true
          ? firstVariant!.visualPath
          : _safeString(json['imageUrl'] ?? json['visualPath'] ?? 'https://via.placeholder.com/300'),
      type: _safeString(json['type']) == '' ? 'time' : _safeString(json['type']),
      variants: variants,
      targets: _parseTargets(json['targets']),
    );
  }

  static List<ExerciseVariant> _parseVariants(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ExerciseVariant.fromJson)
        .toList();
  }

  static List<String> _parseTargets(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<String>().toList();
  }

  /// Parser seguro para strings
  static String _safeString(dynamic value) {
    if (value is String) return value;
    if (value == null) return '';
    return value.toString();
  }

  /// Parser seguro para Map<String, String>
  static Map<String, String> _safeStringMap(dynamic value) {
    if (value is Map) {
      try {
        return Map<String, String>.from(
          value.map(
            (k, v) => MapEntry(
              k.toString(),
              v is String ? v : v.toString(),
            ),
          ),
        );
      } catch (_) {
        return {};
      }
    }
    return {};
  }

  /// Parser seguro para integers
  static int _safeInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}