
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/data/item_data.dart';
import 'package:arcane_odyssey/models/rarity_model.dart';
import 'package:arcane_odyssey/services/rng_service.dart';

void main() {
  group('RNG Service Tests', () {
    test('RNG menghasilkan rarity yang valid', () {
      final rng = RngService(random: Random(42));

      for (var i = 0; i < 1000; i++) {
        final result = rng.rollRarity();

        expect(Rarity.values, contains(result));
      }
    });

    test('RNG dapat menghasilkan semua rarity', () {
      final rng = RngService(random: Random(12345));
      final results = <Rarity>{};

      for (var i = 0; i < 100000; i++) {
        results.add(rng.rollRarity());
      }

      expect(results, containsAll(Rarity.values));
    });

    test('Total bobot rarity harus 100000', () {
      final totalWeight = Rarity.values.fold<int>(
        0,
        (total, rarity) => total + rarity.weight,
      );

      expect(totalWeight, 100000);
    });

    test('Creature yang dipilih harus sesuai rarity', () {
      final rng = RngService(random: Random(42));

      for (final rarity in Rarity.values) {
        final creature = rng.rollCreatureByRarity(rarity);

        expect(creature.rarity, rarity);
      }
    });

    test('Summon menghasilkan creature dari database', () {
      final rng = RngService(random: Random(12345));

      final creature = rng.summonCreature();

      expect(
        ItemData.creatures.any((item) => item.id == creature.id),
        isTrue,
      );
    });
  });
}
