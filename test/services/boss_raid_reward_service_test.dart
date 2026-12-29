import 'package:flutter_test/flutter_test.dart';

import 'package:arcane_odyssey/services/boss_raid_reward_service.dart';

void main() {
  late BossRaidRewardService service;

  setUp(() {
    service = BossRaidRewardService();
  });

  group('BossRaidRewardService', () {
    test('Level 1 First Clear memberikan reward yang benar', () {
      final reward = service.getFirstClearReward(1);

      expect(reward, isNotNull);
      expect(reward!.gold, 2250);
      expect(reward.essence, 750);
      expect(reward.creatureExp, 225);
    });

    test('Level 1 Repeat Clear memberikan reward normal', () {
      final reward = service.getRepeatClearReward(1);

      expect(reward, isNotNull);
      expect(reward!.gold, 1500);
      expect(reward.essence, 500);
      expect(reward.creatureExp, 150);
    });

    test('First Clear memberikan bonus pada semua level', () {
      for (var level = 1; level <= 20; level++) {
        final firstReward = service.getFirstClearReward(level);
        final repeatReward = service.getRepeatClearReward(level);

        expect(firstReward, isNotNull);
        expect(repeatReward, isNotNull);

        final first = firstReward!;
        final repeat = repeatReward!;

        expect(first.gold, greaterThan(repeat.gold));
        expect(first.essence, greaterThan(repeat.essence));
        expect(first.creatureExp, greaterThan(repeat.creatureExp));
      }
    });

    test('Level 10 memiliki reward yang benar', () {
      final repeat = service.getRepeatClearReward(10);
      final first = service.getFirstClearReward(10);

      expect(repeat, isNotNull);
      expect(repeat!.gold, 10000);
      expect(repeat.essence, 2750);
      expect(repeat.creatureExp, 650);

      expect(first, isNotNull);
      expect(first!.gold, 15000);
      expect(first.essence, 4125);
      expect(first.creatureExp, 975);
    });

    test('Level tidak valid tidak memberikan reward', () {
      expect(service.getReward(level: 0, isFirstClear: true), isNull);
      expect(service.getReward(level: 21, isFirstClear: false), isNull);
    });
    test('Level 11 dan 20 memiliki reward', () {
      for (final level in [11, 20]) {
        final first = service.getFirstClearReward(level);
        final repeat = service.getRepeatClearReward(level);

        expect(first, isNotNull);
        expect(repeat, isNotNull);
      }
    });
    test('getReward membedakan First Clear dan Repeat Clear', () {
      final first = service.getReward(level: 3, isFirstClear: true);

      final repeat = service.getReward(level: 3, isFirstClear: false);

      expect(first!.gold, 3750);
      expect(repeat!.gold, 2500);
      expect(first.essence, 1500);
      expect(repeat.essence, 1000);
      expect(first.creatureExp, 375);
      expect(repeat.creatureExp, 250);
    });
  });
}
