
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
}
