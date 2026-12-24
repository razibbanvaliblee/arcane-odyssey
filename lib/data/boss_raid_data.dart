import '../models/boss_raid_model.dart';

class BossRaidData {
  static const String bossName = 'The World Devourer';
  static const String bossTitle = 'The Eater of Worlds';
  static const String bossElement = 'Dark';

  static const String basicAttackName = 'Void Claw';
  static const String basicAttackDescription =
      'Attacks one random Player Creature, dealing damage equal to 1.0x ATK.';

  static const String specialAttackName = 'Essence Devourer';
  static const String specialAttackDescription =
      'Attacks all Player Creatures, dealing 1.5x ATK damage. '
      'Restores 20% of total damage dealt as HP, capped at 5% of maximum HP.';

  static const int specialAttackInterval = 3;
  static const double specialAttackMultiplier = 1.5;
  static const double lifestealPercentage = 0.20;
  static const double maxLifestealPercentage = 0.05;

  static const List<BossRaidLevel> levels = [
    // LEVEL 1
    BossRaidLevel(
      level: 1,
      difficulty: 'Easy',
      maxHp: 30000,
      attack: 650,
      defense: 300,
      speed: 90,
      repeatReward: BossRaidReward(gold: 1500, essence: 500, creatureExp: 150),
      firstClearReward: BossRaidReward(
        gold: 2250,
        essence: 750,
        creatureExp: 225,
      ),
    ),

    // LEVEL 2
    BossRaidLevel(
      level: 2,
      difficulty: 'Easy',
      maxHp: 37500,
      attack: 728,
      defense: 330,
      speed: 92,
      repeatReward: BossRaidReward(gold: 2000, essence: 750, creatureExp: 200),
      firstClearReward: BossRaidReward(
        gold: 3000,
        essence: 1125,
        creatureExp: 300,
      ),
    ),

    // LEVEL 3
    BossRaidLevel(
      level: 3,
      difficulty: 'Normal',
      maxHp: 46875,
      attack: 815,
      defense: 363,
      speed: 94,
      repeatReward: BossRaidReward(gold: 2500, essence: 1000, creatureExp: 250),
      firstClearReward: BossRaidReward(
        gold: 3750,
        essence: 1500,
        creatureExp: 375,
      ),
    ),

    // LEVEL 4
    BossRaidLevel(
      level: 4,
      difficulty: 'Normal',
      maxHp: 58594,
      attack: 913,
      defense: 399,
      speed: 96,
      repeatReward: BossRaidReward(gold: 3000, essence: 1250, creatureExp: 300),
      firstClearReward: BossRaidReward(
        gold: 4500,
        essence: 1875,
        creatureExp: 450,
      ),
    ),

    // LEVEL 5
    BossRaidLevel(
      level: 5,
      difficulty: 'Hard',
      maxHp: 73242,
      attack: 1023,
      defense: 439,
      speed: 98,
      repeatReward: BossRaidReward(gold: 4000, essence: 1500, creatureExp: 350),
      firstClearReward: BossRaidReward(
        gold: 6000,
        essence: 2250,
        creatureExp: 525,
      ),
    ),

    // LEVEL 6
    BossRaidLevel(
      level: 6,
      difficulty: 'Hard',
      maxHp: 95215,
      attack: 1187,
      defense: 496,
      speed: 100,
      repeatReward: BossRaidReward(gold: 5000, essence: 1750, creatureExp: 400),
      firstClearReward: BossRaidReward(
        gold: 7500,
        essence: 2625,
        creatureExp: 600,
      ),
    ),

    // LEVEL 7
    BossRaidLevel(
      level: 7,
      difficulty: 'Extreme',
      maxHp: 123780,
      attack: 1377,
      defense: 561,
      speed: 102,
      repeatReward: BossRaidReward(gold: 6000, essence: 2000, creatureExp: 450),
      firstClearReward: BossRaidReward(
        gold: 9000,
        essence: 3000,
        creatureExp: 675,
      ),
    ),

    // LEVEL 8
    BossRaidLevel(
      level: 8,
      difficulty: 'Extreme',
      maxHp: 160914,
      attack: 1597,
      defense: 634,
      speed: 104,
      repeatReward: BossRaidReward(gold: 7000, essence: 2250, creatureExp: 500),
      firstClearReward: BossRaidReward(
        gold: 10500,
        essence: 3375,
        creatureExp: 750,
      ),
    ),

    // LEVEL 9
    BossRaidLevel(
      level: 9,
      difficulty: 'Nightmare',
      maxHp: 209188,
      attack: 1852,
      defense: 716,
      speed: 106,
      repeatReward: BossRaidReward(gold: 8000, essence: 2500, creatureExp: 550),
      firstClearReward: BossRaidReward(
        gold: 12000,
        essence: 3750,
        creatureExp: 825,
      ),
    ),

    // LEVEL 10
    BossRaidLevel(
      level: 10,
      difficulty: 'Nightmare',
      maxHp: 271944,
      attack: 2148,
      defense: 808,
      speed: 108,
      repeatReward: BossRaidReward(
        gold: 10000,
        essence: 2750,
        creatureExp: 650,
      ),
      firstClearReward: BossRaidReward(
        gold: 15000,
        essence: 4125,
        creatureExp: 975,
      ),
    ),
  ];

  static BossRaidLevel? getLevel(int level) {
    if (level < 1 || level > levels.length) {
      return null;
    }

    return levels[level - 1];
  }

  static bool isLevelUnlocked({
    required int level,
    required int highestClearedLevel,
  }) {
    if (level < 1 || level > levels.length) {
      return false;
    }

    return level <= highestClearedLevel + 1;
  }

  static bool isLevelCleared({
    required int level,
    required int highestClearedLevel,
  }) {
    return level >= 1 && level <= highestClearedLevel;
  }

  static int get totalLevels => levels.length;
}
