class BossRaidReward {
  final int gold;
  final int essence;
  final int creatureExp;

  const BossRaidReward({
    required this.gold,
    required this.essence,
    required this.creatureExp,
  });
}

class BossRaidLevel {
  final int level;
  final String difficulty;

  final int maxHp;
  final int attack;
  final int defense;
  final int speed;

  final BossRaidReward repeatReward;
  final BossRaidReward firstClearReward;

  const BossRaidLevel({
    required this.level,
    required this.difficulty,
    required this.maxHp,
    required this.attack,
    required this.defense,
    required this.speed,
    required this.repeatReward,
    required this.firstClearReward,
  });
}
