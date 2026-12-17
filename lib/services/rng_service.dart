
import 'dart:math';

import '../data/item_data.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';

class RngService {
  static const int maxLuckLevel = 10;
  static const int luckBonusPerLevel = 5;
  static const int weightMultiplier = 100;

  final Random _random;

  RngService({Random? random}) : _random = random ?? Random();

  /// Menghitung bobot rarity setelah mendapatkan bonus Luck.
  int _getAdjustedWeight(Rarity rarity, int luckLevel) {
    if (luckLevel < 0 || luckLevel > maxLuckLevel) {
      throw ArgumentError('Level Luck harus berada antara 0 dan 10.');
    }

    if (rarity.index < Rarity.epic.index) {
      return rarity.weight * weightMultiplier;
    }

    final multiplier =
        weightMultiplier + (luckLevel * luckBonusPerLevel);

    return rarity.weight * multiplier;
  }

  /// Menghasilkan rarity berdasarkan bobot dan level Luck.
  Rarity rollRarity({int luckLevel = 0}) {
    final totalWeight = Rarity.values.fold<int>(
      0,
      (total, rarity) =>
          total + _getAdjustedWeight(rarity, luckLevel),
    );

    final roll = _random.nextInt(totalWeight);
    var cumulativeWeight = 0;

    for (final rarity in Rarity.values.reversed) {
      cumulativeWeight += _getAdjustedWeight(rarity, luckLevel);

      if (roll < cumulativeWeight) {
        return rarity;
      }
    }

    return Rarity.common;
  }

  /// Menghasilkan rarity dengan batas minimum untuk sistem Pity.
  Rarity rollRarityWithMinimum(
    Rarity minimumRarity, {
    int luckLevel = 0,
  }) {
    final eligibleRarities = Rarity.values
        .where((rarity) => rarity.index >= minimumRarity.index)
        .toList();

    final totalWeight = eligibleRarities.fold<int>(
      0,
      (total, rarity) =>
          total + _getAdjustedWeight(rarity, luckLevel),
    );

    final roll = _random.nextInt(totalWeight);
    var cumulativeWeight = 0;

    for (final rarity in eligibleRarities.reversed) {
      cumulativeWeight += _getAdjustedWeight(rarity, luckLevel);

      if (roll < cumulativeWeight) {
        return rarity;
      }
    }

    return minimumRarity;
  }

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

  Creature summonCreature({int luckLevel = 0}) {
    final rarity = rollRarity(luckLevel: luckLevel);
    return rollCreatureByRarity(rarity);
  }
}
