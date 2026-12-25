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
        expect(result, isNot(Rarity.eternal));
      }
    });

    test('RNG dapat menghasilkan semua rarity yang memiliki bobot', () {
      var roll = 0;

      for (final rarity in Rarity.values.reversed) {
        if (rarity.weight <= 0) continue;

        final rng = RngService(random: FixedValueRandom(roll));

        final result = rng.rollRarity();

        expect(result, rarity);

        roll += rarity.weight * 100;
      }
    });

    test('Total bobot rarity harus 100000', () {
      final totalWeight = Rarity.values.fold<int>(
        0,
        (total, rarity) => total + rarity.weight,
      );

      expect(totalWeight, 100000);
    });

    test('Eternal tidak dapat diperoleh melalui Normal Summon', () {
      expect(Rarity.eternal.weight, 0);

      expect(
        ItemData.creatures.any((creature) => creature.rarity == Rarity.eternal),
        isFalse,
      );
    });

    test('Creature yang dipilih harus sesuai rarity', () {
      final rng = RngService(random: Random(42));

      for (final rarity in Rarity.values) {
        if (rarity.weight <= 0) continue;

        final creature = rng.rollCreatureByRarity(rarity);

        expect(creature.rarity, rarity);
      }
    });

    test('Summon menghasilkan creature dari database', () {
      final rng = RngService(random: Random(12345));

      final creature = rng.summonCreature();

      expect(ItemData.creatures.any((item) => item.id == creature.id), isTrue);
    });

    test('Luck meningkatkan peluang rarity tinggi', () {
      final normalRng = RngService(random: FixedValueRandom(1200000));

      final normalResult = normalRng.rollRarity(luckLevel: 0);

      final luckyRng = RngService(random: FixedValueRandom(1200000));

      final luckyResult = luckyRng.rollRarity(luckLevel: 10);

      expect(normalResult, Rarity.rare);
      expect(luckyResult, Rarity.epic);
    });

    test('Luck menolak level di luar rentang 0 sampai 10', () {
      final rng = RngService(random: Random(42));

      expect(() => rng.rollRarity(luckLevel: -1), throwsArgumentError);

      expect(() => rng.rollRarity(luckLevel: 11), throwsArgumentError);
    });
  });
}

class FixedValueRandom implements Random {
  final int fixedValue;

  FixedValueRandom(this.fixedValue);

  @override
  int nextInt(int max) {
    return fixedValue;
  }

  @override
  double nextDouble() => 0.0;

  @override
  bool nextBool() => false;
}
