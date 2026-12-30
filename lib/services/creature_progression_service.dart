class CreatureProgressionService {
  static const int maxLevel = 250;
  static const int minLevel = 1;
  static const int expMaxLevel = 200;

  /// EXP yang dibutuhkan untuk naik ke level berikutnya.
  /// EXP hanya berlaku sampai Level 200.
  static int requiredExpForNextLevel(int level) {
    if (level >= expMaxLevel) return 0;

    return 10 + level;
  }

  /// Apakah creature masih bisa naik level melalui EXP?
  static bool canLevelUpWithExp(int level) {
    return level < expMaxLevel;
  }

  /// Apakah creature sudah masuk progression Gold + Essence?
  static bool requiresResourceLevelUp(int level) {
    return level >= 200 && level < maxLevel;
  }

  /// Biaya Gold berdasarkan level tujuan.
  static int goldCostForNextLevel(int currentLevel) {
    final targetLevel = currentLevel + 1;

    if (targetLevel < 201 || targetLevel > maxLevel) {
      return 0;
    }

    return 50000 + (targetLevel - 201) * 5000;
  }

  /// Biaya Essence berdasarkan level tujuan.
  static int essenceCostForNextLevel(int currentLevel) {
    final targetLevel = currentLevel + 1;

    if (targetLevel < 201 || targetLevel > maxLevel) {
      return 0;
    }

    return 500 + (targetLevel - 201) * 100;
  }

  /// Multiplier stat berdasarkan level.
  ///
  /// Level 1   = 1.0x
  /// Level 150 = 2.5x
  /// Level 200 = 3.0x
  /// Level 250 = 6.0x
  static double statMultiplier(int level) {
    final safeLevel = level.clamp(minLevel, maxLevel);

    if (safeLevel <= 150) {
      return 1.0 + (1.5 * (safeLevel - 1) / 149);
    }

    if (safeLevel <= 200) {
      return 2.5 + (0.5 * (safeLevel - 150) / 50);
    }

    return 3.0 + (3.0 * (safeLevel - 200) / 50);
  }

  /// Menghitung stat creature berdasarkan level.
  static int scaleStat(int baseStat, int level) {
    return (baseStat * statMultiplier(level)).round();
  }

  /// Menambahkan EXP dan menghitung level-up.
  /// EXP hanya dapat meningkatkan level sampai 200.
  static ({int level, int exp}) addExp({
    required int currentLevel,
    required int currentExp,
    required int gainedExp,
  }) {
    var level = currentLevel.clamp(minLevel, maxLevel);
var exp = currentExp < 0 ? 0 : currentExp;

if (level >= expMaxLevel) {
  return (level: level, exp: 0);
}

    exp += gainedExp < 0 ? 0 : gainedExp;

    while (level < expMaxLevel) {
      final required = requiredExpForNextLevel(level);

      if (exp < required) break;

      exp -= required;
      level++;
    }

    if (level == expMaxLevel) {
      exp = 0;
    }

    return (level: level, exp: exp);
  }
}
