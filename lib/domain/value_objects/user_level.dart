enum UserLevel {
  beginner,
  intermediate,
  advanced,
}

extension UserLevelX on UserLevel {
  int get rank {
    switch (this) {
      case UserLevel.beginner:
        return 0;
      case UserLevel.intermediate:
        return 1;
      case UserLevel.advanced:
        return 2;
    }
  }

  String get value {
    return toString().split('.').last;
  }

  bool isAtLeast(UserLevel other) => rank >= other.rank;
  bool isAtMost(UserLevel other) => rank <= other.rank;
}

UserLevel userLevelFromString(String value) {
  final normalized = value.trim().toLowerCase();
  if (normalized.contains('bas')) return UserLevel.beginner;
  if (normalized.contains('inter')) return UserLevel.intermediate;
  if (normalized.contains('adv')) return UserLevel.advanced;
  return UserLevel.beginner;
}

UserLevel userLevelFromStat(double stat) {
  if (stat <= 2.9) return UserLevel.beginner;
  if (stat <= 3.9) return UserLevel.intermediate;
  return UserLevel.advanced;
}
