
import '../models/player_model.dart';
import '../models/summon_result_model.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';
import 'player_service.dart';
import 'rng_service.dart';

class SummonService {
  static const int singleSummonCost = 100;
  static const int tenSummonCost = 1000;

  static const int epicPityLimit = 100;
  static const int legendaryPityLimit = 500;

  final RngService _rngService;
  final PlayerService _playerService;

  SummonService({
    RngService? rngService,
    PlayerService? playerService,
  })  : _rngService = rngService ?? RngService(),
        _playerService = playerService ?? PlayerService();

  SummonResult summon(Player player, {required int quantity}) {
    if (quantity != 1 && quantity != 10) {
      throw ArgumentError('Jumlah summon hanya boleh 1 atau 10.');
    }

    if (player.luckLevel < 0 || player.luckLevel > 10) {
      throw ArgumentError('Level Luck tidak valid.');
    }

    final cost = quantity == 1
        ? singleSummonCost
        : tenSummonCost;

    if (player.gold < cost) {
      throw StateError('Gold tidak mencukupi.');
    }

    var updatedPlayer = _playerService.updateGold(player, -cost);

    final results = <Creature>[];
    var essenceGained = 0;

    for (var i = 0; i < quantity; i++) {
      final rarity = _rollRarityWithPity(updatedPlayer);

      final creature = _rngService.rollCreatureByRarity(rarity);

      final alreadyOwned =
          (updatedPlayer.creatureCollection[creature.id] ?? 0) > 0;

      updatedPlayer = _playerService.addCreature(
        updatedPlayer,
        creature.id,
      );

      if (alreadyOwned) {
        final essence = creature.rarity.essenceValue;

        updatedPlayer = _playerService.addEssence(
          updatedPlayer,
          essence,
        );

        essenceGained += essence;
      }

      updatedPlayer = _updatePityCounters(
        updatedPlayer,
        rarity,
      );

      results.add(creature);
    }

    updatedPlayer = _playerService.updateTotalSummons(
      updatedPlayer,
      quantity,
    );

    return SummonResult(
      creatures: results,
      updatedPlayer: updatedPlayer,
      essenceGained: essenceGained,
    );
  }

  Rarity _rollRarityWithPity(Player player) {
    if (player.legendaryPity >= legendaryPityLimit - 1) {
      return _rngService.rollRarityWithMinimum(
        Rarity.legendary,
        luckLevel: player.luckLevel,
      );
    }

    if (player.epicPity >= epicPityLimit - 1) {
      return _rngService.rollRarityWithMinimum(
        Rarity.epic,
        luckLevel: player.luckLevel,
      );
    }

    return _rngService.rollRarity(
      luckLevel: player.luckLevel,
    );
  }

  Player _updatePityCounters(Player player, Rarity rarity) {
    if (rarity.index >= Rarity.legendary.index) {
      return player.copyWith(
        epicPity: 0,
        legendaryPity: 0,
      );
    }

    if (rarity.index >= Rarity.epic.index) {
      return player.copyWith(
        epicPity: 0,
        legendaryPity: player.legendaryPity + 1,
      );
    }

    return player.copyWith(
      epicPity: player.epicPity + 1,
      legendaryPity: player.legendaryPity + 1,
    );
  }
}
