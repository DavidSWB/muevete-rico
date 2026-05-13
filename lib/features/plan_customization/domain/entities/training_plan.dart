/// HU-17: plan personalizable. El usuario decide días, duración por sesión
/// y enfoque (cardio/fuerza/movilidad/mixto) sobre el programa recomendado.
class TrainingPlan {
  const TrainingPlan({
    required this.uid,
    required this.programId,
    required this.daysPerWeek,
    required this.weekdays,
    required this.minutesPerSession,
    required this.focus,
    required this.updatedAt,
  });

  final String uid;
  final String programId;
  final int daysPerWeek;
  final List<int> weekdays; // 1=lunes ... 7=domingo
  final int minutesPerSession;
  final String focus; // cardio | fuerza | movilidad | mixto
  final DateTime updatedAt;

  TrainingPlan copyWith({
    String? programId,
    int? daysPerWeek,
    List<int>? weekdays,
    int? minutesPerSession,
    String? focus,
    DateTime? updatedAt,
  }) {
    return TrainingPlan(
      uid: uid,
      programId: programId ?? this.programId,
      daysPerWeek: daysPerWeek ?? this.daysPerWeek,
      weekdays: weekdays ?? this.weekdays,
      minutesPerSession: minutesPerSession ?? this.minutesPerSession,
      focus: focus ?? this.focus,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// HU-17 CA-3: ¿hoy toca entrenar según el plan?
  bool isTrainingDay(DateTime now) => weekdays.contains(now.weekday);

  Map<String, dynamic> toMap() => {
        'programId': programId,
        'daysPerWeek': daysPerWeek,
        'weekdays': weekdays,
        'minutesPerSession': minutesPerSession,
        'focus': focus,
        'updatedAt': updatedAt.toIso8601String(),
      };

  static TrainingPlan defaultsFor(String uid, String programId) =>
      TrainingPlan(
        uid: uid,
        programId: programId,
        daysPerWeek: 3,
        weekdays: const [1, 3, 5],
        minutesPerSession: 30,
        focus: 'mixto',
        updatedAt: DateTime.now(),
      );

  static String programIdForDays(int days) {
    return days == 2 ? 'plan_2d_fullbody' : 'plan_3d_lower_upper_full';
  }
}
