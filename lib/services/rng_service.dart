
import 'dart:math';

import '../data/item_data.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';

class RngService {
  final Random _random;

  RngService({Random? random}) : _random = random ?? Random();

  /// Menghasilkan rarity berdasarkan peluang yang telah ditentukan.
  Rarity rollRarity() {
    const totalWeight = 100000;

    final roll = _random.nextInt(totalWeight);
    var cumulativeWeight = 0;

    for (final rarity in Rarity.values.reversed) {
      cumulativeWeight += rarity.weight;

      if (roll < cumulativeWeight) {
        return rarity;
      }
    }

    return Rarity.common;
  }

  /// Memilih satu creature berdasarkan rarity.
  Creature rollCreatureByRarity(Rarity rarity) {
    final availableCreatures = ItemData.creatures
        .where((creature) => creature.rarity == rarity)
        .toList();

    if (availableCreatures.isEmpty) {
      throw StateError(
        'Tidak ada creature dengan rarity ${rarity.displayName}',
      );
    }

    final randomIndex = _random.nextInt(availableCreatures.length);

    return availableCreatures[randomIndex];
  }

  /// Mengacak rarity sekaligus memilih creature.
  Creature summonCreature() {
    final rarity = rollRarity();

    return rollCreatureByRarity(rarity);
  }
 
  /// Memilih rarity berdasarkan batas minimum.
Rarity rollRarityWithMinimum(Rarity minimumRarity) {
  final eligibleRarities = Rarity.values
      .where((rarity) => rarity.index >= minimumRarity.index)
      .toList();

  final totalWeight = eligibleRarities.fold<int>(
    0,
    (total, rarity) => total + rarity.weight,
  );

  final roll = _random.nextInt(totalWeight);
  var cumulativeWeight = 0;

  for (final rarity in eligibleRarities.reversed) {
    cumulativeWeight += rarity.weight;

    if (roll < cumulativeWeight) {
      return rarity;
    }
  }

  return minimumRarity;
}

}
