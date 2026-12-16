
import '../models/player_model.dart';

class PlayerService {
  /// Menambahkan atau mengurangi Gold.
  Player updateGold(Player player, int amount) {
    final newGold = player.gold + amount;

    if (newGold < 0) {
      throw StateError('Gold tidak mencukupi.');
    }

    return player.copyWith(gold: newGold);
  }

  /// Menambahkan Essence.
  Player addEssence(Player player, int amount) {
    if (amount < 0) {
      throw ArgumentError('Jumlah Essence tidak boleh negatif.');
    }

    return player.copyWith(
      essence: player.essence + amount,
    );
  }

  /// Mengurangi Essence.
  Player spendEssence(Player player, int amount) {
    if (amount < 0) {
      throw ArgumentError('Jumlah Essence tidak boleh negatif.');
    }

    if (player.essence < amount) {
      throw StateError('Essence tidak mencukupi.');
    }

    return player.copyWith(
      essence: player.essence - amount,
    );
  }

  /// Menambahkan creature ke koleksi pemain.
  Player addCreature(Player player, String creatureId) {
    final updatedCollection = Map<String, int>.from(
      player.creatureCollection,
    );

    updatedCollection[creatureId] =
        (updatedCollection[creatureId] ?? 0) + 1;

    return player.copyWith(
      creatureCollection: updatedCollection,
    );
  }

  /// Memperbarui jumlah summon pemain.
  Player updateTotalSummons(Player player, int amount) {
    if (amount < 0) {
      throw ArgumentError('Jumlah summon tidak boleh negatif.');
    }

    return player.copyWith(
      totalSummons: player.totalSummons + amount,
    );
  }
}
