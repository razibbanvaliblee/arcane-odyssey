
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/models/rarity_model.dart';
import 'package:arcane_odyssey/services/rng_service.dart';
import 'package:arcane_odyssey/services/summon_service.dart';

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
  group('Summon Service Tests', () {
    late SummonService summonService;
    late Player player;

    setUp(() {
      summonService = SummonService(
        rngService: RngService(random: Random(42)),
      );

      player = Player(
        gold: 2000,
        essence: 0,
        lastActive: DateTime(2026, 1, 1),
      );
    });

    test('Single summon mengurangi 100 Gold', () {
      final result = summonService.summon(player, quantity: 1);

      expect(result.updatedPlayer.gold, 1900);
      expect(result.creatures.length, 1);
    });

    test('10x summon mengurangi 1000 Gold', () {
      final result = summonService.summon(player, quantity: 10);

      expect(result.updatedPlayer.gold, 1000);
      expect(result.creatures.length, 10);
    });

    test('Total summon bertambah sesuai jumlah summon', () {
      final single = summonService.summon(player, quantity: 1);
      final ten = summonService.summon(player, quantity: 10);

      expect(single.updatedPlayer.totalSummons, 1);
      expect(ten.updatedPlayer.totalSummons, 10);
    });

    test('Creature hasil summon masuk ke koleksi', () {
      final result = summonService.summon(player, quantity: 10);

      final totalOwned = result.updatedPlayer.creatureCollection.values
          .fold<int>(0, (total, count) => total + count);

      expect(totalOwned, 10);
    });

    test('Summon gagal jika Gold tidak mencukupi', () {
      final poorPlayer = player.copyWith(gold: 50);

      expect(
        () => summonService.summon(poorPlayer, quantity: 1),
        throwsA(isA<StateError>()),
      );
    });

    test('Summon menolak jumlah selain 1 dan 10', () {
      expect(
        () => summonService.summon(player, quantity: 5),
        throwsArgumentError,
      );
    });

    test('Data Player asli tidak berubah setelah summon', () {
      final result = summonService.summon(player, quantity: 1);

      expect(player.gold, 2000);
      expect(player.totalSummons, 0);
      expect(player.creatureCollection, isEmpty);
      expect(result.updatedPlayer.gold, 1900);
    });

    test('Creature pertama kali diperoleh tidak menghasilkan Essence', () {
      final controlledService = SummonService(
        rngService: RngService(random: FixedRandom()),
      );

      final result = controlledService.summon(player, quantity: 1);

      expect(result.essenceGained, 0);
      expect(result.updatedPlayer.essence, 0);
      expect(result.updatedPlayer.creatureCollection.values.first, 1);
    });

    test('Creature duplikat menghasilkan Essence sesuai rarity', () {
      final controlledService = SummonService(
        rngService: RngService(random: FixedRandom()),
      );

      final firstSummon = controlledService.summon(
        player,
        quantity: 1,
      );

      final secondSummon = controlledService.summon(
        firstSummon.updatedPlayer,
        quantity: 1,
      );

      expect(secondSummon.essenceGained, 2000);
      expect(secondSummon.updatedPlayer.essence, 2000);
      expect(
        secondSummon.updatedPlayer.creatureCollection.values.first,
        2,
      );
    });

    test('Epic Pity menjamin Epic+ pada summon ke-100', () {
      final controlledService = SummonService(
        rngService: RngService(random: MaxRandom()),
      );

      final pityPlayer = player.copyWith(
        epicPity: 99,
        legendaryPity: 0,
      );

      final result = controlledService.summon(
        pityPlayer,
        quantity: 1,
      );

      expect(
        result.creatures.first.rarity.index,
        greaterThanOrEqualTo(Rarity.epic.index),
      );

      expect(result.updatedPlayer.epicPity, 0);
    });

    test('Legendary Pity menjamin Legendary+ pada summon ke-500', () {
      final controlledService = SummonService(
        rngService: RngService(random: MaxRandom()),
      );

      final pityPlayer = player.copyWith(
        epicPity: 99,
        legendaryPity: 499,
      );

      final result = controlledService.summon(
        pityPlayer,
        quantity: 1,
      );

      expect(
        result.creatures.first.rarity.index,
        greaterThanOrEqualTo(Rarity.legendary.index),
      );

      expect(result.updatedPlayer.epicPity, 0);
      expect(result.updatedPlayer.legendaryPity, 0);
    });

    test('Legendary Pity memiliki prioritas ketika kedua pity aktif', () {
      final controlledService = SummonService(
        rngService: RngService(random: MaxRandom()),
      );

      final pityPlayer = player.copyWith(
        epicPity: 99,
        legendaryPity: 499,
      );

      final result = controlledService.summon(
        pityPlayer,
        quantity: 1,
      );

      expect(
        result.creatures.first.rarity.index,
        greaterThanOrEqualTo(Rarity.legendary.index),
      );
    });

    test('10x summon memproses pity secara berurutan', () {
      final controlledService = SummonService(
        rngService: RngService(random: MaxRandom()),
      );

      final pityPlayer = player.copyWith(
        epicPity: 98,
        legendaryPity: 0,
      );

      final result = controlledService.summon(
        pityPlayer,
        quantity: 10,
      );

      expect(
        result.creatures.any(
          (creature) => creature.rarity.index >= Rarity.epic.index,
        ),
        isTrue,
      );

      expect(result.updatedPlayer.epicPity, 8);
      expect(result.updatedPlayer.legendaryPity, 10);
    });
  });
}
