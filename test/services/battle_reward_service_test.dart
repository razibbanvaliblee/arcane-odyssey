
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

    test('Boss First Clear gives 600 Gold and 25 Essence', () {
      final reward = service.generateBossFirstClearReward();

      expect(reward.gold, 600);
      expect(reward.essence, 25);
    });

    test('Boss Repeat reward stays within expected range', () {
      for (var i = 0; i < 100; i++) {
        final reward = service.generateBossRepeatReward();

        expect(reward.gold, inInclusiveRange(350, 450));
        expect(reward.essence, inInclusiveRange(10, 15));
      }
    });
  });
}
