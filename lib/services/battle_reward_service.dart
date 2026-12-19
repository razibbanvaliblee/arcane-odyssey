
import 'dart:math';

class BattleReward {
  final int gold;
  final int essence;

  const BattleReward({
    required this.gold,
    required this.essence,
  });
}

class BattleRewardService {
  final Random _random;

  BattleRewardService({Random? random})
      : _random = random ?? Random();

  /// Random reward untuk Forest Outskirts.
  BattleReward generateForestOutskirtsReward() {
    return BattleReward(
      gold: 100 + _random.nextInt(51),
      essence: 2 + _random.nextInt(3),
    );
  }

  /// Reward ketika pertama kali mengalahkan Boss.
  BattleReward generateBossFirstClearReward() {
    return const BattleReward(
      gold: 600,
      essence: 25,
    );
  }

  /// Random reward ketika mengalahkan Boss yang sudah pernah dikalahkan.
  BattleReward generateBossRepeatReward() {
    return BattleReward(
      gold: 350 + _random.nextInt(101),
      essence: 10 + _random.nextInt(6),
    );
  }
}
