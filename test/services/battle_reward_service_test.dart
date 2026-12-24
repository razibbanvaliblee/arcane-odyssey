import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/services/battle_reward_service.dart';

void main() {
  group('BattleRewardService', () {
    late BattleRewardService service;

    setUp(() {
      service = BattleRewardService(random: Random(42));
    });

    test('Normal Forest reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateForestOutskirtsReward();
        expect(reward.gold, inInclusiveRange(100, 150));
        expect(reward.essence, inInclusiveRange(2, 4));
      }
    });

    test('Normal Ashen Volcano reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateAshenVolcanoReward();
        expect(reward.gold, inInclusiveRange(150, 200));
        expect(reward.essence, inInclusiveRange(3, 5));
      }
    });

    test('Normal Frozen Abyss reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateFrozenAbyssReward();
        expect(reward.gold, inInclusiveRange(200, 250));
        expect(reward.essence, inInclusiveRange(4, 6));
      }
    });

    test('Normal Abyssal Realm reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateAbyssalRealmReward();
        expect(reward.gold, inInclusiveRange(250, 350));
        expect(reward.essence, inInclusiveRange(5, 8));
      }
    });

    test('Normal Battle reward uses the correct Region', () {
      final forestReward = service.generateNormalBattleReward(
        'forest_outskirts',
      );
      final volcanoReward = service.generateNormalBattleReward('ashen_volcano');
      final frozenReward = service.generateNormalBattleReward('frozen_abyss');
      final abyssalReward = service.generateNormalBattleReward('abyssal_realm');

      expect(forestReward.gold, inInclusiveRange(100, 150));
      expect(forestReward.essence, inInclusiveRange(2, 4));
      expect(volcanoReward.gold, inInclusiveRange(150, 200));
      expect(volcanoReward.essence, inInclusiveRange(3, 5));
      expect(frozenReward.gold, inInclusiveRange(200, 250));
      expect(frozenReward.essence, inInclusiveRange(4, 6));
      expect(abyssalReward.gold, inInclusiveRange(250, 350));
      expect(abyssalReward.essence, inInclusiveRange(5, 8));
    });

    test('Unknown Region Normal reward throws ArgumentError', () {
      expect(
        () => service.generateNormalBattleReward('unknown_region'),
        throwsArgumentError,
      );
    });

    test('Forest Boss First Clear gives 600 Gold and 25 Essence', () {
      final reward = service.generateBossFirstClearReward();
      expect(reward.gold, 600);
      expect(reward.essence, 25);
    });

    test('Ashen Boss First Clear gives 1000 Gold and 40 Essence', () {
      final reward = service.generateBossFirstClearReward(
        regionId: 'ashen_volcano',
      );
      expect(reward.gold, 1000);
      expect(reward.essence, 40);
    });

    test('Frozen Boss First Clear gives 1500 Gold and 60 Essence', () {
      final reward = service.generateBossFirstClearReward(
        regionId: 'frozen_abyss',
      );
      expect(reward.gold, 1500);
      expect(reward.essence, 60);
    });

    test('Abyssal Boss First Clear gives 3000 Gold and 120 Essence', () {
      final reward = service.generateBossFirstClearReward(
        regionId: 'abyssal_realm',
      );
      expect(reward.gold, 3000);
      expect(reward.essence, 120);
    });

    test('Unknown Region Boss First Clear throws ArgumentError', () {
      expect(
        () => service.generateBossFirstClearReward(regionId: 'unknown_region'),
        throwsArgumentError,
      );
    });

    test('Forest Boss Repeat reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateBossRepeatReward();
        expect(reward.gold, inInclusiveRange(350, 450));
        expect(reward.essence, inInclusiveRange(10, 15));
      }
    });

    test('Ashen Boss Repeat reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateBossRepeatReward(
          regionId: 'ashen_volcano',
        );
        expect(reward.gold, inInclusiveRange(500, 700));
        expect(reward.essence, inInclusiveRange(15, 20));
      }
    });

    test('Frozen Boss Repeat reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateBossRepeatReward(
          regionId: 'frozen_abyss',
        );
        expect(reward.gold, inInclusiveRange(700, 900));
        expect(reward.essence, inInclusiveRange(20, 25));
      }
    });

    test('Abyssal Boss Repeat reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateBossRepeatReward(
          regionId: 'abyssal_realm',
        );
        expect(reward.gold, inInclusiveRange(1200, 1600));
        expect(reward.essence, inInclusiveRange(40, 60));
      }
    });

    test('Unknown Region Boss Repeat throws ArgumentError', () {
      expect(
        () => service.generateBossRepeatReward(regionId: 'unknown_region'),
        throwsArgumentError,
      );
    });

    test('Cursed Hollow Normal reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateNormalBattleReward('the_cursed_hollow');
        expect(reward.gold, inInclusiveRange(300, 400));
        expect(reward.essence, inInclusiveRange(7, 10));
      }
    });

    test('Cursed Hollow Boss First Clear gives 5000 Gold and 200 Essence', () {
      final reward = service.generateBossFirstClearReward(
        regionId: 'the_cursed_hollow',
      );
      expect(reward.gold, 5000);
      expect(reward.essence, 200);
    });

    test('Cursed Hollow Boss Repeat reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateBossRepeatReward(
          regionId: 'the_cursed_hollow',
        );
        expect(reward.gold, inInclusiveRange(2000, 2500));
        expect(reward.essence, inInclusiveRange(60, 80));
      }
    });

    // ============================================================
    // ETERNAL AUTUMN
    // ============================================================

    test('Eternal Autumn EXP reward is 125', () {
      expect(service.getRegionExp('eternal_autumn'), 125);
    });

    test('Eternal Autumn Normal reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateNormalBattleReward('eternal_autumn');

        expect(reward.gold, inInclusiveRange(400, 500));
        expect(reward.essence, inInclusiveRange(9, 12));
        expect(reward.exp, 125);
      }
    });

    test('Eternal Autumn Boss First Clear gives 6500 Gold and 250 Essence', () {
      final reward = service.generateBossFirstClearReward(
        regionId: 'eternal_autumn',
      );

      expect(reward.gold, 6500);
      expect(reward.essence, 250);
      expect(reward.exp, 625);
    });

    test('Eternal Autumn Boss Repeat reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateBossRepeatReward(
          regionId: 'eternal_autumn',
        );

        expect(reward.gold, inInclusiveRange(2500, 3000));
        expect(reward.essence, inInclusiveRange(80, 100));
        expect(reward.exp, 625);
      }
    });

    // ============================================================
    // SHATTERED NEXUS
    // ============================================================

    test('Shattered Nexus EXP reward is 150', () {
      expect(service.getRegionExp('shattered_nexus'), 150);
    });

    test('Shattered Nexus Normal reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateNormalBattleReward('shattered_nexus');

        expect(reward.gold, inInclusiveRange(500, 650));
        expect(reward.essence, inInclusiveRange(12, 16));
        expect(reward.exp, 150);
      }
    });

    test(
      'Shattered Nexus Boss First Clear gives 10000 Gold and 350 Essence',
      () {
        final reward = service.generateBossFirstClearReward(
          regionId: 'shattered_nexus',
        );

        expect(reward.gold, 10000);
        expect(reward.essence, 350);
        expect(reward.exp, 750);
      },
    );

    test('Shattered Nexus Boss Repeat reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateBossRepeatReward(
          regionId: 'shattered_nexus',
        );

        expect(reward.gold, inInclusiveRange(4000, 5000));
        expect(reward.essence, inInclusiveRange(120, 150));
        expect(reward.exp, 750);
      }
    });
  });
}
