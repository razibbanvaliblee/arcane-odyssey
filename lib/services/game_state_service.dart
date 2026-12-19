import 'package:flutter/foundation.dart';

import '../models/player_model.dart';
import '../models/summon_result_model.dart';
import 'save_service.dart';
import 'summon_service.dart';
import 'battle_reward_service.dart';

class GameStateService extends ChangeNotifier {
  Player _player;

  final SaveService _saveService;
  final SummonService _summonService;
  final BattleRewardService _battleRewardService;

  final Set<String> _claimedBattleIds = {};

  GameStateService({
    required Player initialPlayer,
    SaveService? saveService,
    SummonService? summonService,
    BattleRewardService? battleRewardService,
  })  : _player = initialPlayer,
        _saveService = saveService ?? SaveService(),
        _summonService = summonService ?? SummonService(),
        _battleRewardService =
            battleRewardService ?? BattleRewardService();

  Player get player => _player;

  /// Menyimpan lineup battle pemain.
  Future<void> saveLineup(List<String> creatureIds) async {
    if (creatureIds.length != 4) {
      return;
    }

    // Pastikan tidak ada ID creature yang duplikat.
    final uniqueIds = creatureIds.toSet();

    if (uniqueIds.length != 4) {
      return;
    }

    _player = _player.copyWith(
      savedLineup: List<String>.from(creatureIds),
    );

    notifyListeners();

    await _saveService.savePlayer(_player);
  }

  Future<SummonResult> summon({
    required int quantity,
  }) async {
    final result = _summonService.summon(
      _player,
      quantity: quantity,
    );

    _player = result.updatedPlayer;

    notifyListeners();

    await _saveService.savePlayer(_player);

    return result;
  }

  /// Mengurangi Essence jika saldo pemain mencukupi.
  Future<bool> spendEssence(int amount) async {
    if (amount < 0 || _player.essence < amount) {
      return false;
    }

    if (amount == 0) {
      return true;
    }

    _player = _player.copyWith(
      essence: _player.essence - amount,
    );

    notifyListeners();

    await _saveService.savePlayer(_player);

    return true;
  }

  /// Memberikan reward kemenangan satu kali untuk setiap battle.
  /// Mengembalikan null jika battle sudah pernah diklaim.
  Future<BattleReward?> claimForestOutskirtsReward({
    required String battleId,
  }) async {
    if (battleId.trim().isEmpty ||
        _claimedBattleIds.contains(battleId)) {
      return null;
    }

    final reward =
        _battleRewardService.generateForestOutskirtsReward();

    _claimedBattleIds.add(battleId);

    _player = _player.copyWith(
      gold: _player.gold + reward.gold,
      essence: _player.essence + reward.essence,
    );

    notifyListeners();

    await _saveService.savePlayer(_player);

    return reward;
  }

  Future<void> saveGame() async {
    await _saveService.savePlayer(_player);
  }
}