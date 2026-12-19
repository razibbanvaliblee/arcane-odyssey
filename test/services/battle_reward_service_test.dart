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

    test('Normal Battle reward uses the correct Region', () {
      final forestReward =
          service.generateNormalBattleReward('forest_outskirts');

      final volcanoReward =
          service.generateNormalBattleReward('ashen_volcano');

      expect(forestReward.gold, inInclusiveRange(100, 150));
      expect(forestReward.essence, inInclusiveRange(2, 4));

      expect(volcanoReward.gold, inInclusiveRange(150, 200));
      expect(volcanoReward.essence, inInclusiveRange(3, 5));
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
  });
}