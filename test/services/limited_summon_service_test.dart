import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/data/limited_event_data.dart';
import 'package:arcane_odyssey/services/limited_summon_service.dart';

class FixedRandom implements Random {
  @override
  int nextInt(int max) => 0;

  @override
  double nextDouble() => 0.0;

  @override
  bool nextBool() => false;
}

class MaxRandom implements Random {
  @override
  int nextInt(int max) => max - 1;

  @override
  double nextDouble() => 0.999999;

  @override
  bool nextBool() => true;
}

void main() {
  group('Limited Summon Service Tests', () {
    late LimitedSummonService service;
    late Player player;

    final event = LimitedEventData.createScpFoundationEvent(
      startAt: DateTime.utc(2026, 12, 22, 14, 3),
    );

    final activeTime = DateTime.utc(2026, 12, 23);

    setUp(() {
      service = LimitedSummonService(random: Random(42));

      player = Player(
        gold: 50000,
        essence: 250,
        totalSummons: 50,
        epicPity: 40,
        legendaryPity: 200,
        eventTickets: 20,
        lastActive: DateTime(2026, 12, 20),
      );
    });

    test('Summon x1 mengurangi 1000 Gold', () {
      final result = service.summon(
        player,
        event,
        quantity: 1,
        now: activeTime,
      );

      expect(result.updatedPlayer.gold, 49000);
    });

    test('Summon x10 mengurangi 10000 Gold', () {
      final result = service.summon(
        player,
        event,
        quantity: 10,
        now: activeTime,
      );

      expect(result.updatedPlayer.gold, 40000);
    });

    test('Random token minimum adalah 1', () {
      final minimumService = LimitedSummonService(random: FixedRandom());

      final result = minimumService.summon(
        player,
        event,
        quantity: 1,
        now: activeTime,
      );

      expect(result.tokenRewards, [1]);
      expect(result.tokensGained, 1);
    });

    test('Random token maksimum adalah 10', () {
      final maximumService = LimitedSummonService(random: MaxRandom());

      final result = maximumService.summon(
        player,
        event,
        quantity: 1,
        now: activeTime,
      );

      expect(result.tokenRewards, [10]);
      expect(result.tokensGained, 10);
    });

    test('Summon x10 melakukan 10 kali random token', () {
      final result = service.summon(
        player,
        event,
        quantity: 10,
        now: activeTime,
      );

      expect(result.tokenRewards.length, 10);

      for (final reward in result.tokenRewards) {
        expect(reward, inInclusiveRange(1, 10));
      }

      expect(result.tokensGained, result.tokenRewards.reduce((a, b) => a + b));
    });

    test('Summon x10 menghasilkan total minimum 10 token', () {
      final minimumService = LimitedSummonService(random: FixedRandom());

      final result = minimumService.summon(
        player,
        event,
        quantity: 10,
        now: activeTime,
      );

      expect(result.tokensGained, 10);
      expect(result.tokenRewards, List.filled(10, 1));
    });

    test('Summon x10 menghasilkan total maksimum 100 token', () {
      final maximumService = LimitedSummonService(random: MaxRandom());

      final result = maximumService.summon(
        player,
        event,
        quantity: 10,
        now: activeTime,
      );

      expect(result.tokensGained, 100);
      expect(result.tokenRewards, List.filled(10, 10));
    });

    test('Token ditambahkan ke event yang benar', () {
      final testPlayer = player.copyWith(
        eventTokens: const {'other_event': 50},
        eventSummons: const {'other_event': 20},
      );

      final result = service.summon(
        testPlayer,
        event,
        quantity: 1,
        now: activeTime,
      );

      expect(result.updatedPlayer.eventTokens[event.id], result.tokensGained);

      expect(result.updatedPlayer.eventTokens['other_event'], 50);
      expect(result.updatedPlayer.eventSummons['other_event'], 20);
    });

    test('Summon tidak memberikan creature atau Essence', () {
      final result = service.summon(
        player,
        event,
        quantity: 10,
        now: activeTime,
      );

      expect(result.creatures, isEmpty);
      expect(result.essenceGained, 0);
      expect(result.updatedPlayer.essence, player.essence);
      expect(result.updatedPlayer.creatureCollection, isEmpty);
    });

    test('Summon tidak menggunakan atau mengurangi Event Ticket', () {
      final result = service.summon(
        player,
        event,
        quantity: 1,
        now: activeTime,
      );

      expect(result.updatedPlayer.eventTickets, 20);
    });

    test('Summon mencatat jumlah summon event', () {
      final result = service.summon(
        player,
        event,
        quantity: 10,
        now: activeTime,
      );

      expect(result.updatedPlayer.eventSummons[event.id], 10);
    });

    test('Summon tidak mengubah Normal Summon pity', () {
      final result = service.summon(
        player,
        event,
        quantity: 10,
        now: activeTime,
      );

      expect(result.updatedPlayer.totalSummons, 50);
      expect(result.updatedPlayer.epicPity, 40);
      expect(result.updatedPlayer.legendaryPity, 200);
    });

    test('Data Player asli tidak berubah', () {
      service.summon(player, event, quantity: 1, now: activeTime);

      expect(player.gold, 50000);
      expect(player.eventTokens, isEmpty);
      expect(player.eventSummons, isEmpty);
      expect(player.eventTickets, 20);
    });

    test('Summon gagal jika Gold tidak mencukupi', () {
      final poorPlayer = player.copyWith(gold: 999);

      expect(
        () => service.summon(poorPlayer, event, quantity: 1, now: activeTime),
        throwsA(isA<StateError>()),
      );
    });

    test('Summon x10 gagal jika Gold tidak mencukupi', () {
      final poorPlayer = player.copyWith(gold: 9999);

      expect(
        () => service.summon(poorPlayer, event, quantity: 10, now: activeTime),
        throwsA(isA<StateError>()),
      );
    });

    test('Summon menolak quantity selain 1 dan 10', () {
      expect(
        () => service.summon(player, event, quantity: 5, now: activeTime),
        throwsArgumentError,
      );
    });

    test('Summon gagal jika event belum dimulai', () {
      expect(
        () => service.summon(
          player,
          event,
          quantity: 1,
          now: event.startAt.subtract(const Duration(seconds: 1)),
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Summon gagal jika event sudah berakhir', () {
      expect(
        () => service.summon(player, event, quantity: 1, now: event.endAt),
        throwsA(isA<StateError>()),
      );
    });

    test('Summon berulang mengakumulasi token', () {
      final first = service.summon(
        player,
        event,
        quantity: 10,
        now: activeTime,
      );

      final second = service.summon(
        first.updatedPlayer,
        event,
        quantity: 10,
        now: activeTime,
      );

      expect(
        second.updatedPlayer.eventTokens[event.id],
        first.tokensGained + second.tokensGained,
      );

      expect(second.updatedPlayer.eventSummons[event.id], 20);
      expect(second.updatedPlayer.gold, 30000);
    });

    test('Exchange Shop menukar token dengan creature', () {
      final creature = event.creatures.first;
      final reward = event.exchangeRewards.firstWhere(
        (item) => item.creatureId == creature.id,
      );

      final testPlayer = player.copyWith(
        eventTokens: {event.id: reward.tokenCost},
      );

      final updatedPlayer = service.exchangeReward(
        testPlayer,
        event,
        creature.id,
        now: activeTime,
      );

      expect(updatedPlayer.eventTokens[event.id], 0);
      expect(updatedPlayer.creatureCollection[creature.id], 1);
    });

    test('Exchange gagal jika token tidak mencukupi', () {
      final reward = event.exchangeRewards.first;

      final testPlayer = player.copyWith(
        eventTokens: {event.id: reward.tokenCost - 1},
      );

      expect(
        () => service.exchangeReward(
          testPlayer,
          event,
          reward.creatureId,
          now: activeTime,
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
