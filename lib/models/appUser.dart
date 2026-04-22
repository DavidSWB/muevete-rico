class AppUser {
  final String id;
  final String email;
  final String username;
  final int age;
  final String sex;
  final double weight;
  final double height;
  final Map<String, dynamic> stats;


  AppUser({
    required this.id,
    required this.email,
    required this.username,
    required this.age,
    required this.sex,
    required this.weight,
    required this.height,
    required this.stats,
  });

  // Mapeo desde Firebase (Firestore)
  factory AppUser.fromMap(Map<String, dynamic> data, String documentId) {
    return AppUser(
      id: documentId,
      email: data['email'] ?? '',
      username: data['username'] ?? '',
      age: data['age'] ?? 0,
      sex: data['sex'] ?? '',
      weight: (data['weight'] ?? 0).toDouble(),
      height: (data['height'] ?? 0).toDouble(),
      stats: data['stats'] ?? {},
    );
  }

  // Mapeo hacia Firebase
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'username': username,
      'age': age,
      'sex': sex,
      'weight': weight,
      'height': height,
      'stats': stats,
    };
  }
}