
import 'package:flutter/foundation.dart';

import '../models/player_model.dart';
import '../models/summon_result_model.dart';
import '../models/shop_package_model.dart';
import '../models/limited_creature_model.dart';
import '../data/region_data.dart';

import 'save_service.dart';
import 'summon_service.dart';
import 'battle_reward_service.dart';
import 'shop_service.dart';
import 'region_progress_service.dart';

class GameStateService extends ChangeNotifier {
  Player _player;

  final SaveService _saveService;
  final SummonService _summonService;
  final BattleRewardService _battleRewardService;
  final ShopService _shopService;
  final RegionProgressService _regionProgressService;

  final Set<String> _claimedBattleIds = {};

  GameStateService({
    required Player initialPlayer,
    SaveService? saveService,
    SummonService? summonService,
    BattleRewardService? battleRewardService,
    ShopService? shopService,
    RegionProgressService? regionProgressService,
  })  : _player = initialPlayer,
        _saveService = saveService ?? SaveService(),
        _summonService = summonService ?? SummonService(),
        _battleRewardService =
            battleRewardService ?? BattleRewardService(),
        _shopService = shopService ?? ShopService(),
        _regionProgressService =
            regionProgressService ?? RegionProgressService();

  Player get player => _player;

  /// Menyimpan lineup battle pemain.
  Future<void> saveLineup(List<String> creatureIds) async {
    if (creatureIds.length != 4) {
      return;
    }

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

  /// Membeli Limited Creature dari Arcane Shop.
  Future<void> purchaseLimitedCreature(
    LimitedCreature limitedCreature,
  ) async {
    _player = _shopService.purchaseLimitedCreature(
      _player,
      limitedCreature,
    );

    notifyListeners();

    await _saveService.savePlayer(_player);
  }

  /// Mengklaim paket Gold atau Essence dari Arcane Shop.
  /// Klaim dapat dilakukan tanpa batas.
  Future<void> claimShopPackage(
    ShopPackage package,
  ) async {
    _player = _shopService.claimPackage(
      _player,
      package,
    );

    notifyListeners();

    await _saveService.savePlayer(_player);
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

  /// Mencatat kemenangan Normal Battle pada Region tertentu.
  ///
  /// Panggil fungsi ini hanya ketika pemain benar-benar menang
  /// dalam Normal Battle, bukan ketika kalah atau melawan Boss.
  Future<bool> recordRegionNormalWin({
    required String regionId,
  }) async {
    final region = RegionData.findById(regionId);

    if (region == null) {
      return false;
    }

    final updatedPlayer =
        _regionProgressService.recordNormalWin(
      player: _player,
      region: region,
    );

    if (identical(updatedPlayer, _player)) {
      return false;
    }

    _player = updatedPlayer;

    notifyListeners();

    await _saveService.savePlayer(_player);

    return true;
  }

  /// Mencatat kemenangan Boss pertama kali.
  ///
  /// Jika berhasil, Boss ditandai sudah dikalahkan dan
  /// Region berikutnya akan terbuka.
  Future<bool> recordRegionBossClear({
    required String regionId,
  }) async {
    final region = RegionData.findById(regionId);

    if (region == null) {
      return false;
    }

    final updatedPlayer =
        _regionProgressService.recordBossClear(
      player: _player,
      region: region,
    );

    if (identical(updatedPlayer, _player)) {
      return false;
    }

    _player = updatedPlayer;

    notifyListeners();

    await _saveService.savePlayer(_player);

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
        _claimedBattleIds.contains(battleId)) {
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

    _player = updatedPlayer.copyWith(
      gold: updatedPlayer.gold + reward.gold,
      essence: updatedPlayer.essence + reward.essence,
    );

    _claimedBattleIds.add(battleId);

    notifyListeners();

    await _saveService.savePlayer(_player);

    return reward;
  }

  /// Mengklaim reward kemenangan Forest Outskirts
  /// satu kali untuk setiap battle dalam sesi aplikasi.
    /// Mengklaim reward kemenangan Normal Battle
  /// berdasarkan Region, satu kali untuk setiap battle.
  Future<BattleReward?> claimNormalBattleReward({
    required String battleId,
    required String regionId,
  }) async {
    if (battleId.trim().isEmpty ||
        _claimedBattleIds.contains(battleId)) {
      return null;
    }

    if (RegionData.findById(regionId) == null) {
      return null;
    }

    final reward =
        _battleRewardService.generateNormalBattleReward(regionId);

    _claimedBattleIds.add(battleId);

    _player = _player.copyWith(
      gold: _player.gold + reward.gold,
      essence: _player.essence + reward.essence,
    );

    notifyListeners();

    await _saveService.savePlayer(_player);

    return reward;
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

  Future<void> saveGame() async {
    await _saveService.savePlayer(_player);
  }
}
