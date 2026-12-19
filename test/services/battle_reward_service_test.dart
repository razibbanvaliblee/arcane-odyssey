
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

    test('Normal Battle reward uses the correct Region', () {
      final forestReward =
          service.generateNormalBattleReward('forest_outskirts');

      final volcanoReward =
          service.generateNormalBattleReward('ashen_volcano');

      final frozenReward =
          service.generateNormalBattleReward('frozen_abyss');

      expect(forestReward.gold, inInclusiveRange(100, 150));
      expect(forestReward.essence, inInclusiveRange(2, 4));

      expect(volcanoReward.gold, inInclusiveRange(150, 200));
      expect(volcanoReward.essence, inInclusiveRange(3, 5));

      expect(frozenReward.gold, inInclusiveRange(200, 250));
      expect(frozenReward.essence, inInclusiveRange(4, 6));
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
  });
}
