
import 'dart:math';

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
}
