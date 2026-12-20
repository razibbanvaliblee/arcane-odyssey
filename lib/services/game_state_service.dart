
import 'package:flutter/foundation.dart';

import '../models/player_model.dart';
import '../models/summon_result_model.dart';
import '../models/shop_package_model.dart';
import '../models/limited_creature_model.dart';
import '../models/limited_event_model.dart';
import '../models/limited_summon_result_model.dart';
import '../data/region_data.dart';

import 'save_service.dart';
import 'summon_service.dart';
import 'limited_summon_service.dart';
import 'battle_reward_service.dart';
import 'shop_service.dart';
import 'region_progress_service.dart';

class GameStateService extends ChangeNotifier {
  Player _player;

  final SaveService _saveService;
  final SummonService _summonService;
  final LimitedSummonService _limitedSummonService;
  final BattleRewardService _battleRewardService;
  final ShopService _shopService;
  final RegionProgressService _regionProgressService;

  final Set<String> _claimedBattleIds = {};
  final Set<String> _processingBattleIds = {};

  GameStateService({
    required Player initialPlayer,
    SaveService? saveService,
    SummonService? summonService,
    LimitedSummonService? limitedSummonService,
    BattleRewardService? battleRewardService,
    ShopService? shopService,
    RegionProgressService? regionProgressService,
  })  : _player = initialPlayer,
        _saveService = saveService ?? SaveService(),
        _summonService = summonService ?? SummonService(),
        _limitedSummonService =
            limitedSummonService ?? LimitedSummonService(),
        _battleRewardService =
            battleRewardService ?? BattleRewardService(),
        _shopService = shopService ?? ShopService(),
        _regionProgressService =
            regionProgressService ?? RegionProgressService();

  Player get player => _player;

  /// Menyimpan lineup battle pemain.
  Future<void> saveLineup(List<String> creatureIds) async {
    if (creatureIds.length != 4) return;

    if (creatureIds.toSet().length != 4) return;

    final updatedPlayer = _player.copyWith(
      savedLineup: List<String>.from(creatureIds),
    );

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();
  }

  /// Menjalankan Normal Summon x1 atau x10.
  Future<SummonResult> summon({
    required int quantity,
  }) async {
    final result = _summonService.summon(
      _player,
      quantity: quantity,
    );

    await _saveService.savePlayer(result.updatedPlayer);

    _player = result.updatedPlayer;
    notifyListeners();

    return result;
  }

  /// Membeli Special Event Summon Ticket menggunakan Gold.
  Future<void> purchaseEventTickets(
    LimitedEvent event, {
    required int quantity,
  }) async {
    final updatedPlayer = _limitedSummonService.purchaseTickets(
      _player,
      event,
      quantity: quantity,
    );

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();
  }

  /// Menjalankan Limited Summon x1 atau x10.
  Future<LimitedSummonResult> limitedSummon(
    LimitedEvent event, {
    required int quantity,
  }) async {
    final result = _limitedSummonService.summon(
      _player,
      event,
      quantity: quantity,
    );

    await _saveService.savePlayer(result.updatedPlayer);

    _player = result.updatedPlayer;
    notifyListeners();

    return result;
  }


  /// Menukar Event Token dengan creature dari Exchange Shop.
  Future<void> exchangeEventReward(
    LimitedEvent event,
    String creatureId,
  ) async {
    final updatedPlayer = _limitedSummonService.exchangeReward(
      _player,
      event,
      creatureId,
    );

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();
  }

  /// Membeli Limited Creature dari Arcane Shop.
  Future<void> purchaseLimitedCreature(
    LimitedCreature limitedCreature,
  ) async {
    final updatedPlayer = _shopService.purchaseLimitedCreature(
      _player,
      limitedCreature,
    );

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();
  }

  /// Mengklaim paket Gold atau Essence dari Arcane Shop.
  /// Klaim dapat dilakukan tanpa batas.
  Future<void> claimShopPackage(
    ShopPackage package,
  ) async {
    final updatedPlayer = _shopService.claimPackage(
      _player,
      package,
    );

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();
  }

  /// Mengurangi Essence jika saldo pemain mencukupi.
  Future<bool> spendEssence(int amount) async {
    if (amount < 0 || _player.essence < amount) {
      return false;
    }

    if (amount == 0) return true;

    final updatedPlayer = _player.copyWith(
      essence: _player.essence - amount,
    );

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();

    return true;
  }

  /// Mencatat kemenangan Normal Battle pada Region tertentu.
  Future<bool> recordRegionNormalWin({
    required String regionId,
  }) async {
    final region = RegionData.findById(regionId);

    if (region == null) return false;

    final updatedPlayer = _regionProgressService.recordNormalWin(
      player: _player,
      region: region,
    );

    if (identical(updatedPlayer, _player)) {
      return false;
    }

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();

    return true;
  }

  /// Mencatat kemenangan Boss pertama kali.
  ///
  /// Fungsi ini dipertahankan untuk kompatibilitas.
  /// Klaim reward Boss sudah menangani pencatatan First Clear.
  Future<bool> recordRegionBossClear({
    required String regionId,
  }) async {
    final region = RegionData.findById(regionId);

    if (region == null) return false;

    final updatedPlayer = _regionProgressService.recordBossClear(
      player: _player,
      region: region,
    );

    if (identical(updatedPlayer, _player)) {
      return false;
    }

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();

    return true;
  }

  /// Mengklaim reward kemenangan Boss.
  ///
  /// First Clear membuka Region berikutnya dan memberikan
  /// reward tetap. Repeat Clear memberikan reward random.
  Future<BattleReward?> claimBossReward({
    required String battleId,
    required String regionId,
  }) async {
    if (battleId.trim().isEmpty ||
        _claimedBattleIds.contains(battleId) ||
        _processingBattleIds.contains(battleId)) {
      return null;
    }

    final region = RegionData.findById(regionId);

    if (region == null ||
        !_regionProgressService.isBossUnlocked(
          _player,
          region,
        )) {
      return null;
    }

    _processingBattleIds.add(battleId);

    try {
      final isFirstClear =
          !_regionProgressService.isBossCleared(
        _player,
        region,
      );

      Player updatedPlayer = _player;

      if (isFirstClear) {
        updatedPlayer = _regionProgressService.recordBossClear(
          player: _player,
          region: region,
        );

        if (identical(updatedPlayer, _player)) {
          return null;
        }
      }

      final reward = isFirstClear
          ? _battleRewardService.generateBossFirstClearReward(
              regionId: regionId,
            )
          : _battleRewardService.generateBossRepeatReward(
              regionId: regionId,
            );

      final rewardedPlayer = updatedPlayer.copyWith(
        gold: updatedPlayer.gold + reward.gold,
        essence: updatedPlayer.essence + reward.essence,
      );

      // Simpan dahulu sebelum memperbarui state.
      await _saveService.savePlayer(rewardedPlayer);

      _player = rewardedPlayer;
      _claimedBattleIds.add(battleId);

      notifyListeners();

      return reward;
    } finally {
      _processingBattleIds.remove(battleId);
    }
  }

  /// Mengklaim reward kemenangan Normal Battle.
  Future<BattleReward?> claimNormalBattleReward({
    required String battleId,
    required String regionId,
  }) async {
    if (battleId.trim().isEmpty ||
        _claimedBattleIds.contains(battleId) ||
        _processingBattleIds.contains(battleId)) {
      return null;
    }

    if (RegionData.findById(regionId) == null) {
      return null;
    }

    _processingBattleIds.add(battleId);

    try {
      final reward =
          _battleRewardService.generateNormalBattleReward(regionId);

      final rewardedPlayer = _player.copyWith(
        gold: _player.gold + reward.gold,
        essence: _player.essence + reward.essence,
      );

      // Simpan dahulu sebelum memperbarui state.
      await _saveService.savePlayer(rewardedPlayer);

      _player = rewardedPlayer;
      _claimedBattleIds.add(battleId);

      notifyListeners();

      return reward;
    } finally {
      _processingBattleIds.remove(battleId);
    }
  }

  /// Backward compatibility untuk klaim reward Forest Outskirts.
  Future<BattleReward?> claimForestOutskirtsReward({
    required String battleId,
  }) {
    return claimNormalBattleReward(
      battleId: battleId,
      regionId: 'forest_outskirts',
    );
  }

  /// Menyimpan seluruh data permainan.
  Future<void> saveGame() async {
    await _saveService.savePlayer(_player);
  }
}
