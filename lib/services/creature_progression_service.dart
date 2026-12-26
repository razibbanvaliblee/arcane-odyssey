class CreatureProgressionService {
  static const int maxLevel = 200;
  static const int minLevel = 1;

  /// EXP yang dibutuhkan untuk naik ke level berikutnya.
  static int requiredExpForNextLevel(int level) {
    if (level >= maxLevel) return 0;

    return 10 + level;
  }

  /// Multiplier stat berdasarkan level.
  ///
  /// Level 1   = 1.0x
  /// Level 150 = 2.5x
  /// Level 200 = 3.0x
  static double statMultiplier(int level) {
    final safeLevel = level.clamp(minLevel, maxLevel);

    if (safeLevel == 150) return 2.5;
    if (safeLevel == 200) return 3.0;

    if (safeLevel < 150) {
      return 1.0 + (1.5 * (safeLevel - 1) / 149);
    }

    return 2.5 + (0.5 * (safeLevel - 150) / 50);
  }

  /// Menghitung stat creature berdasarkan level.
  static int scaleStat(int baseStat, int level) {
    return (baseStat * statMultiplier(level)).round();
  }

  /// Menambahkan EXP dan menghitung level-up.
  /// EXP yang tersisa disimpan untuk level berikutnya.
  static ({int level, int exp}) addExp({
    required int currentLevel,
    required int currentExp,
    required int gainedExp,
  }) {
    var level = currentLevel.clamp(minLevel, maxLevel);
    var exp = currentExp < 0 ? 0 : currentExp;

    if (level == maxLevel) {
      return (level: level, exp: 0);
    }

    exp += gainedExp < 0 ? 0 : gainedExp;

    while (level < maxLevel) {
      final required = requiredExpForNextLevel(level);

      if (exp < required) break;

      exp -= required;
      level++;
    }

    if (level == maxLevel) {
      exp = 0;
    }

    return (level: level, exp: exp);
  }
}
