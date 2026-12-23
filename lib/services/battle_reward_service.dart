import 'dart:math';

class BattleReward {
  final int gold;
  final int essence;
  final int exp;

  const BattleReward({
    required this.gold,
    required this.essence,
    required this.exp,
  });
}

class BattleRewardService {
  final Random _random;

  BattleRewardService({Random? random}) : _random = random ?? Random();

  /// EXP reward berdasarkan Region.
  int getRegionExp(String regionId) {
    switch (regionId) {
      case 'forest_outskirts':
        return 20;
      case 'ashen_volcano':
        return 35;
      case 'frozen_abyss':
        return 50;
      case 'abyssal_realm':
        return 75;
      case 'the_cursed_hollow':
        return 100;
      case 'eternal_autumn':
        return 125;
      default:
        throw ArgumentError('Region tidak dikenal: $regionId');
    }
  }

  /// Random reward Normal Battle Forest Outskirts.
  BattleReward generateForestOutskirtsReward() {
    return BattleReward(
      gold: 100 + _random.nextInt(51),
      essence: 2 + _random.nextInt(3),
      exp: 20,
    );
  }

  /// Random reward Normal Battle Ashen Volcano.
  BattleReward generateAshenVolcanoReward() {
    return BattleReward(
      gold: 150 + _random.nextInt(51),
      essence: 3 + _random.nextInt(3),
      exp: 35,
    );
  }

  /// Random reward Normal Battle Frozen Abyss.
  BattleReward generateFrozenAbyssReward() {
    return BattleReward(
      gold: 200 + _random.nextInt(51),
      essence: 4 + _random.nextInt(3),
      exp: 50,
    );
  }

  /// Random reward Normal Battle Abyssal Realm.
  BattleReward generateAbyssalRealmReward() {
    return BattleReward(
      gold: 250 + _random.nextInt(101),
      essence: 5 + _random.nextInt(4),
      exp: 75,
    );
  }

  /// Random reward Normal Battle The Cursed Hollow.
  BattleReward generateCursedHollowReward() {
    return BattleReward(
      gold: 300 + _random.nextInt(101),
      essence: 7 + _random.nextInt(4),
      exp: 100,
    );
  }

  /// Random reward Normal Battle Eternal Autumn.
  BattleReward generateEternalAutumnReward() {
    return BattleReward(
      gold: 400 + _random.nextInt(101),
      essence: 9 + _random.nextInt(4),
      exp: 125,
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
      case 'eternal_autumn':
        return generateEternalAutumnReward();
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
        return const BattleReward(gold: 600, essence: 25, exp: 100);
      case 'ashen_volcano':
        return const BattleReward(gold: 1000, essence: 40, exp: 175);
      case 'frozen_abyss':
        return const BattleReward(gold: 1500, essence: 60, exp: 250);
      case 'abyssal_realm':
        return const BattleReward(gold: 3000, essence: 120, exp: 375);
      case 'the_cursed_hollow':
        return const BattleReward(gold: 5000, essence: 200, exp: 500);
      case 'eternal_autumn':
        return const BattleReward(gold: 6500, essence: 250, exp: 625);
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
          exp: 100,
        );
      case 'ashen_volcano':
        return BattleReward(
          gold: 500 + _random.nextInt(201),
          essence: 15 + _random.nextInt(6),
          exp: 175,
        );
      case 'frozen_abyss':
        return BattleReward(
          gold: 700 + _random.nextInt(201),
          essence: 20 + _random.nextInt(6),
          exp: 250,
        );
      case 'abyssal_realm':
        return BattleReward(
          gold: 1200 + _random.nextInt(401),
          essence: 40 + _random.nextInt(21),
          exp: 375,
        );
      case 'the_cursed_hollow':
        return BattleReward(
          gold: 2000 + _random.nextInt(501),
          essence: 60 + _random.nextInt(21),
          exp: 500,
        );
      case 'eternal_autumn':
        return BattleReward(
          gold: 2500 + _random.nextInt(501),
          essence: 80 + _random.nextInt(21),
          exp: 625,
        );
      default:
        throw ArgumentError('Region tidak dikenal: $regionId');
    }
  }
}
