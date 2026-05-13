import '../value_objects/user_level.dart';

/// Variant information for an exercise, used to resolve the correct load for a user.
class ExerciseVariant {
  const ExerciseVariant({
    required this.variantId,
    required this.requiredLevel,
    required this.name,
    required this.description,
    required this.visualPath,
  });

  final String variantId;
  final String requiredLevel;
  final Map<String, String> name;
  final Map<String, String> description;
  final String visualPath;

  UserLevel get requiredUserLevel => userLevelFromString(requiredLevel);

  factory ExerciseVariant.fromJson(Map<String, dynamic> json) {
    return ExerciseVariant(
      variantId: _safeString(json['variantId'] ?? json['id']),
      requiredLevel: _safeString(json['requiredLevel']),
      name: _safeStringMap(json['name']),
      description: _safeStringMap(json['description']),
      visualPath: _safeString(json['visualPath'] ?? json['visual_path'] ?? json['imageUrl']),
    );
  }

  static String _safeString(dynamic value) {
    if (value is String) return value;
    if (value == null) return '';
    return value.toString();
  }

  static Map<String, String> _safeStringMap(dynamic value) {
    if (value is Map) {
      try {
        return Map<String, String>.from(
          value.map(
            (k, v) => MapEntry(k.toString(), v is String ? v : v.toString()),
          ),
        );
      } catch (_) {
        return {};
      }
    }
    return {};
  }
}
