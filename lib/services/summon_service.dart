
import '../models/player_model.dart';
import '../models/summon_result_model.dart';
import '../services/player_service.dart';
import '../services/rng_service.dart';
import '../models/rarity_model.dart';
import '../models/item_model.dart';

class SummonService {
  static const int singleSummonCost = 100;
  static const int tenSummonCost = 1000;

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
      final creature = _rngService.summonCreature();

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
}
