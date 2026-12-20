
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/models/rarity_model.dart';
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

    final eventStart = DateTime.utc(2026, 12, 20);
    final event = LimitedEventData.createAncientGodsEvent(
      startAt: DateTime.utc(2026, 12, 20),
    );

    final activeTime = DateTime.utc(2026, 12, 21);

    setUp(() {
      service = LimitedSummonService(
        random: Random(42),
      );

      player = Player(
        gold: 5000,
        eventTickets: 20,
        lastActive: DateTime(2026, 12, 20),
      );
    });

    test('Pembelian tiket mengurangi Gold dan menambah tiket', () {
      final result = service.purchaseTickets(
        player,
        event,
        quantity: 5,
        now: activeTime,
      );

      expect(result.gold, 4750);
      expect(result.eventTickets, 25);
    });

    test('Pembelian tiket gagal jika Gold tidak mencukupi', () {
      final poorPlayer = player.copyWith(gold: 10);

      expect(
        () => service.purchaseTickets(
          poorPlayer,
          event,
          quantity: 1,
          now: activeTime,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Pembelian tiket menolak jumlah tidak valid', () {
      expect(
        () => service.purchaseTickets(
          player,
          event,
          quantity: 0,
          now: activeTime,
        ),
        throwsArgumentError,
      );
    });

    test('Summon x1 menghasilkan 1 creature dan 1 token', () {
      final result = service.summon(
        player,
        event,
        quantity: 1,
        now: activeTime,
      );

      expect(result.creatures.length, 1);
      expect(result.tokensGained, 1);
      expect(result.updatedPlayer.eventTickets, 19);
      expect(result.updatedPlayer.eventTokens[event.id], 1);
      expect(result.updatedPlayer.eventSummons[event.id], 1);
    });

    test('Summon x10 menghasilkan 10 creature dan 10 token', () {
      final result = service.summon(
        player,
        event,
        quantity: 10,
        now: activeTime,
      );

      expect(result.creatures.length, 10);
      expect(result.tokensGained, 10);
      expect(result.updatedPlayer.eventTickets, 10);
      expect(result.updatedPlayer.eventTokens[event.id], 10);
      expect(result.updatedPlayer.eventSummons[event.id], 10);
    });

    test('Summon gagal jika tiket tidak mencukupi', () {
      final poorPlayer = player.copyWith(eventTickets: 0);

      expect(
        () => service.summon(
          poorPlayer,
          event,
          quantity: 1,
          now: activeTime,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Summon menolak jumlah selain 1 dan 10', () {
      expect(
        () => service.summon(
          player,
          event,
          quantity: 5,
          now: activeTime,
        ),
        throwsArgumentError,
      );
    });

    test('Summon gagal jika event belum dimulai', () {
      expect(
        () => service.summon(
          player,
          event,
          quantity: 1,
          now: eventStart.subtract(
            const Duration(seconds: 1),
          ),
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Summon gagal jika event sudah berakhir', () {
      expect(
        () => service.summon(
          player,
          event,
          quantity: 1,
          now: event.endAt,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Limited Summon tidak mengubah Normal Pity dan Total Summon', () {
      final testPlayer = player.copyWith(
        totalSummons: 50,
        epicPity: 40,
        legendaryPity: 200,
      );

      final result = service.summon(
        testPlayer,
        event,
        quantity: 1,
        now: activeTime,
      );

      expect(result.updatedPlayer.totalSummons, 50);
      expect(result.updatedPlayer.epicPity, 40);
      expect(result.updatedPlayer.legendaryPity, 200);
    });

    test('Data Player asli tidak berubah setelah Limited Summon', () {
      final result = service.summon(
        player,
        event,
        quantity: 1,
        now: activeTime,
      );

      expect(player.eventTickets, 20);
      expect(player.eventTokens, isEmpty);
      expect(player.eventSummons, isEmpty);
      expect(player.creatureCollection, isEmpty);

      expect(result.updatedPlayer.eventTickets, 19);
    });

    test('Token antar event tersimpan secara terpisah', () {
      final testPlayer = player.copyWith(
        eventTokens: const {
          'future_event_01': 50,
        },
        eventSummons: const {
          'future_event_01': 20,
        },
      );

      final result = service.summon(
        testPlayer,
        event,
        quantity: 1,
        now: activeTime,
      );

      expect(result.updatedPlayer.eventTokens[event.id], 1);
      expect(result.updatedPlayer.eventTokens['future_event_01'], 50);

      expect(result.updatedPlayer.eventSummons[event.id], 1);
      expect(result.updatedPlayer.eventSummons['future_event_01'], 20);
    });

    test('RNG menghasilkan rarity sesuai batas bobot', () {
      final lowestService = LimitedSummonService(
        random: FixedRandom(),
      );

      final highestService = LimitedSummonService(
        random: MaxRandom(),
      );

      final lowestResult = lowestService.summon(
        player,
        event,
        quantity: 1,
        now: activeTime,
      );

      final highestResult = highestService.summon(
        player,
        event,
        quantity: 1,
        now: activeTime,
      );

      expect(
        lowestResult.creatures.first.rarity,
        Rarity.mythical,
      );

      expect(
        highestResult.creatures.first.rarity,
        Rarity.celestial,
      );
    });

    test('Summon berulang tetap memberikan satu token per summon', () {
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

      expect(second.tokensGained, 10);
      expect(second.updatedPlayer.eventTokens[event.id], 20);
      expect(second.updatedPlayer.eventSummons[event.id], 20);
      expect(second.updatedPlayer.eventTickets, 0);
    });
  });
}
