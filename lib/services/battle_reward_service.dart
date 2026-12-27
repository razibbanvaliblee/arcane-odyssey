import 'dart:math';

class BattleReward {
  final int gold;
  final int essence;
  final int exp;
  final int nexusTokens;
  final int abyssalCore;

  const BattleReward({
    required this.gold,
    required this.essence,
    required this.exp,
    this.nexusTokens = 0,
    this.abyssalCore = 0,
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
      case 'shattered_nexus':
        return 150;
      case 'ashen_dominion':
        return 175;
      case 'abyssal_kingdom':
        return 200;
      default:
        throw ArgumentError('Region tidak dikenal: $regionId');
    }
  }

  BattleReward generateForestOutskirtsReward() {
    return BattleReward(
      gold: 100 + _random.nextInt(51),
      essence: 2 + _random.nextInt(3),
      exp: 20,
    );
  }

  BattleReward generateAshenVolcanoReward() {
    return BattleReward(
      gold: 150 + _random.nextInt(51),
      essence: 3 + _random.nextInt(3),
      exp: 35,
    );
  }

  BattleReward generateFrozenAbyssReward() {
    return BattleReward(
      gold: 200 + _random.nextInt(51),
      essence: 4 + _random.nextInt(3),
      exp: 50,
    );
  }

  BattleReward generateAbyssalRealmReward() {
    return BattleReward(
      gold: 250 + _random.nextInt(101),
      essence: 5 + _random.nextInt(4),
      exp: 75,
    );
  }

  BattleReward generateCursedHollowReward() {
    return BattleReward(
      gold: 300 + _random.nextInt(101),
      essence: 7 + _random.nextInt(4),
      exp: 100,
    );
  }

  BattleReward generateEternalAutumnReward() {
    return BattleReward(
      gold: 400 + _random.nextInt(101),
      essence: 9 + _random.nextInt(4),
      exp: 125,
    );
  }

  /// Reward Normal Battle Shattered Nexus.
  BattleReward generateShatteredNexusReward() {
    return BattleReward(
      gold: 500 + _random.nextInt(151),
      essence: 12 + _random.nextInt(5),
      exp: 150,
      nexusTokens: 10 + _random.nextInt(11),
    );
  }

  /// Reward Normal Battle Ashen Dominion.
  BattleReward generateAshenDominionReward() {
    return BattleReward(
      gold: 650 + _random.nextInt(151),
      essence: 15 + _random.nextInt(5),
      exp: 175,
    );
  }

  /// Reward Normal Battle Abyssal Kingdom.
  BattleReward generateAbyssalKingdomReward() {
    return BattleReward(
      gold: 800 + _random.nextInt(201),
      essence: 20 + _random.nextInt(6),
      exp: 200,
      abyssalCore: 15 + _random.nextInt(11),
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
      case 'shattered_nexus':
        return generateShatteredNexusReward();
      case 'ashen_dominion':
        return generateAshenDominionReward();
      case 'abyssal_kingdom':
        return generateAbyssalKingdomReward();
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
      case 'shattered_nexus':
        return const BattleReward(
          gold: 10000,
          essence: 350,
          exp: 750,
          nexusTokens: 500,
        );
      case 'ashen_dominion':
        return const BattleReward(gold: 12500, essence: 450, exp: 875);
      case 'abyssal_kingdom':
        return const BattleReward(
          gold: 15000,
          essence: 500,
          exp: 1000,
          abyssalCore: 500,
        );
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
      case 'shattered_nexus':
        return BattleReward(
          gold: 4000 + _random.nextInt(1001),
          essence: 120 + _random.nextInt(31),
          exp: 750,
          nexusTokens: 100 + _random.nextInt(101),
        );
      case 'ashen_dominion':
        return BattleReward(
          gold: 5000 + _random.nextInt(1001),
          essence: 150 + _random.nextInt(31),
          exp: 875,
        );
      case 'abyssal_kingdom':
        return BattleReward(
          gold: 6000 + _random.nextInt(1001),
          essence: 200 + _random.nextInt(51),
          exp: 1000,
          abyssalCore: 100 + _random.nextInt(51),
        );
      default:
        throw ArgumentError('Region tidak dikenal: $regionId');
    }
  }
}
