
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

  /// Random reward Normal Battle Forest Outskirts.
  BattleReward generateForestOutskirtsReward() {
    return BattleReward(
      gold: 100 + _random.nextInt(51),
      essence: 2 + _random.nextInt(3),
    );
  }

  /// Random reward Normal Battle Ashen Volcano.
  BattleReward generateAshenVolcanoReward() {
    return BattleReward(
      gold: 150 + _random.nextInt(51),
      essence: 3 + _random.nextInt(3),
    );
  }

  /// Random reward Normal Battle Frozen Abyss.
  BattleReward generateFrozenAbyssReward() {
    return BattleReward(
      gold: 200 + _random.nextInt(51),
      essence: 4 + _random.nextInt(3),
    );
  }

  /// Random reward Normal Battle Abyssal Realm.
  BattleReward generateAbyssalRealmReward() {
    return BattleReward(
      gold: 250 + _random.nextInt(101),
      essence: 5 + _random.nextInt(4),
    );
  }

  /// Random reward Normal Battle The Cursed Hollow.
  BattleReward generateCursedHollowReward() {
    return BattleReward(
      gold: 300 + _random.nextInt(101),
      essence: 7 + _random.nextInt(4),
    );
  }

  /// Reward Normal Battle berdasarkan Region.
  BattleReward generateNormalBattleReward(String regionId) {
    switch (regionId) {
      case 'forest_outskirts':
        return generateForestOutskirtsReward();
      case 'ashen_volcano':
        return generateAshenVolcanoReward();
      case 'frozen_abyss':
        return generateFrozenAbyssReward();
      case 'abyssal_realm':
        return generateAbyssalRealmReward();
      case 'the_cursed_hollow':
        return generateCursedHollowReward();
      default:
        throw ArgumentError('Region tidak dikenal: $regionId');
    }
  }

  /// Reward Boss First Clear berdasarkan Region.
  BattleReward generateBossFirstClearReward({
    String regionId = 'forest_outskirts',
  }) {
    switch (regionId) {
      case 'forest_outskirts':
        return const BattleReward(gold: 600, essence: 25);
      case 'ashen_volcano':
        return const BattleReward(gold: 1000, essence: 40);
      case 'frozen_abyss':
        return const BattleReward(gold: 1500, essence: 60);
      case 'abyssal_realm':
        return const BattleReward(gold: 3000, essence: 120);
      case 'the_cursed_hollow':
        return const BattleReward(gold: 5000, essence: 200);
      default:
        throw ArgumentError('Region tidak dikenal: $regionId');
    }
  }

  /// Reward Boss Repeat berdasarkan Region.
  BattleReward generateBossRepeatReward({
    String regionId = 'forest_outskirts',
  }) {
    switch (regionId) {
      case 'forest_outskirts':
        return BattleReward(
          gold: 350 + _random.nextInt(101),
          essence: 10 + _random.nextInt(6),
        );
      case 'ashen_volcano':
        return BattleReward(
          gold: 500 + _random.nextInt(201),
          essence: 15 + _random.nextInt(6),
        );
      case 'frozen_abyss':
        return BattleReward(
          gold: 700 + _random.nextInt(201),
          essence: 20 + _random.nextInt(6),
        );
      case 'abyssal_realm':
        return BattleReward(
          gold: 1200 + _random.nextInt(401),
          essence: 40 + _random.nextInt(21),
        );
      case 'the_cursed_hollow':
        return BattleReward(
          gold: 2000 + _random.nextInt(501),
          essence: 60 + _random.nextInt(21),
        );
      default:
        throw ArgumentError('Region tidak dikenal: $regionId');
    }
  }
}
