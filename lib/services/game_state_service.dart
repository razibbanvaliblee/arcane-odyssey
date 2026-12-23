import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/limited_event_data.dart';
import '../data/region_data.dart';
import '../models/player_model.dart';
import '../models/summon_result_model.dart';
import '../models/shop_package_model.dart';
import '../models/limited_creature_model.dart';
import '../models/limited_event_model.dart';
import '../models/limited_summon_result_model.dart';

import 'save_service.dart';
import 'summon_service.dart';
import 'limited_summon_service.dart';
import 'battle_reward_service.dart';
import 'shop_service.dart';
import 'region_progress_service.dart';
import 'creature_progression_service.dart';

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

  Timer? _eldenRingRuneExpiryTimer;

  GameStateService({
    required Player initialPlayer,
    SaveService? saveService,
    SummonService? summonService,
    LimitedSummonService? limitedSummonService,
    BattleRewardService? battleRewardService,
    ShopService? shopService,
    RegionProgressService? regionProgressService,
  }) : _player = initialPlayer,
       _saveService = saveService ?? SaveService(),
       _summonService = summonService ?? SummonService(),
       _limitedSummonService = limitedSummonService ?? LimitedSummonService(),
       _battleRewardService = battleRewardService ?? BattleRewardService(),
       _shopService = shopService ?? ShopService(),
       _regionProgressService =
           regionProgressService ?? RegionProgressService() {
    _scheduleEldenRingRuneExpiry();
  }

  Player get player => _player;

  // ============================================================
  // ELDEN RING GREAT RUNE EXPIRY
  // ============================================================

  /// Menjadwalkan penghapusan Great Rune saat event berakhir.
  void _scheduleEldenRingRuneExpiry() {
    final endAt = LimitedEventData.eldenRingEvent.endAt.toUtc();
    final remaining = endAt.difference(DateTime.now().toUtc());

    _eldenRingRuneExpiryTimer?.cancel();

    _eldenRingRuneExpiryTimer = Timer(
      remaining.isNegative ? Duration.zero : remaining,
      () {
        unawaited(_expireEldenRingRunes());
      },
    );
  }

  /// Menghapus Great Rune tanpa mengganggu Event Token event lain.
  Future<void> _expireEldenRingRunes() async {
    final eventId = LimitedEventData.eldenRingId;
    final endAt = LimitedEventData.eldenRingEvent.endAt.toUtc();

    // Pastikan event benar-benar sudah berakhir.
    if (DateTime.now().toUtc().isBefore(endAt)) {
      _scheduleEldenRingRuneExpiry();
      return;
    }

    // Tidak ada saldo Great Rune yang perlu dihapus.
    if (!_player.eventTokens.containsKey(eventId)) {
      return;
    }

    final updatedTokens = Map<String, int>.from(_player.eventTokens)
      ..remove(eventId);

    final updatedPlayer = _player.copyWith(eventTokens: updatedTokens);

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();
  }

  // ============================================================
  // PLAYER SAVE
  // ============================================================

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
  Future<SummonResult> summon({required int quantity}) async {
    final result = _summonService.summon(_player, quantity: quantity);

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
  Future<void> purchaseLimitedCreature(LimitedCreature limitedCreature) async {
    final updatedPlayer = _shopService.purchaseLimitedCreature(
      _player,
      limitedCreature,
    );

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();
  }

  /// Mengklaim paket Gold atau Essence dari Arcane Shop.
  Future<void> claimShopPackage(ShopPackage package) async {
    final updatedPlayer = _shopService.claimPackage(_player, package);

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

    final updatedPlayer = _player.copyWith(essence: _player.essence - amount);

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();

    return true;
  }

  /// Mencatat kemenangan Normal Battle pada Region tertentu.
  Future<bool> recordRegionNormalWin({required String regionId}) async {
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
  /// Dipertahankan untuk kompatibilitas.
  /// Klaim reward Boss juga menangani pencatatan First Clear.
  Future<bool> recordRegionBossClear({required String regionId}) async {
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

  /// Memberikan EXP kepada empat creature yang mengikuti battle.
  ///
  /// Level dan EXP disimpan berdasarkan Creature ID.
  /// Duplicate creature dengan ID sama berbagi progression.
  Player _applyCreatureExp({
    required Player player,
    required List<String> creatureIds,
    required int gainedExp,
  }) {
    final levels = Map<String, int>.from(player.creatureLevels);
    final expMap = Map<String, int>.from(player.creatureExp);

    for (final creatureId in creatureIds.toSet()) {
      final result = CreatureProgressionService.addExp(
        currentLevel: levels[creatureId] ?? 1,
        currentExp: expMap[creatureId] ?? 0,
        gainedExp: gainedExp,
      );

      levels[creatureId] = result.level;
      expMap[creatureId] = result.exp;
    }

    return player.copyWith(creatureLevels: levels, creatureExp: expMap);
  }

  /// Memastikan empat creature yang mengikuti battle valid dan dimiliki.
  bool _hasValidBattleTeam(List<String> creatureIds) {
    if (creatureIds.length != 4 || creatureIds.toSet().length != 4) {
      return false;
    }

    for (final creatureId in creatureIds) {
      if (creatureId.trim().isEmpty ||
          (_player.creatureCollection[creatureId] ?? 0) <= 0) {
        return false;
      }
    }

    return true;
  }

  /// Mengklaim reward kemenangan Boss.
  ///
  /// First Clear membuka Region berikutnya dan memberikan reward tetap.
  /// Repeat Clear memberikan reward random.
  /// Empat anggota tim mendapatkan EXP penuh.
  Future<BattleReward?> claimBossReward({
    required String battleId,
    required String regionId,
    required List<String> creatureIds,
  }) async {
    if (battleId.trim().isEmpty ||
        _claimedBattleIds.contains(battleId) ||
        _processingBattleIds.contains(battleId)) {
      return null;
    }

    if (!_hasValidBattleTeam(creatureIds)) {
      return null;
    }

    final region = RegionData.findById(regionId);

    if (region == null ||
        !_regionProgressService.isBossUnlocked(_player, region)) {
      return null;
    }

    _processingBattleIds.add(battleId);

    try {
      final isFirstClear = !_regionProgressService.isBossCleared(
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
          : _battleRewardService.generateBossRepeatReward(regionId: regionId);

      updatedPlayer = updatedPlayer.copyWith(
        gold: updatedPlayer.gold + reward.gold,
        essence: updatedPlayer.essence + reward.essence,
      );

      final rewardedPlayer = _applyCreatureExp(
        player: updatedPlayer,
        creatureIds: creatureIds,
        gainedExp: reward.exp,
      );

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
  /// Empat anggota tim mendapatkan EXP penuh.
  Future<BattleReward?> claimNormalBattleReward({
    required String battleId,
    required String regionId,
    required List<String> creatureIds,
  }) async {
    if (battleId.trim().isEmpty ||
        _claimedBattleIds.contains(battleId) ||
        _processingBattleIds.contains(battleId)) {
      return null;
    }

    if (!_hasValidBattleTeam(creatureIds)) {
      return null;
    }

    if (RegionData.findById(regionId) == null) {
      return null;
    }

    _processingBattleIds.add(battleId);

    try {
      final reward = _battleRewardService.generateNormalBattleReward(regionId);

      final updatedPlayer = _player.copyWith(
        gold: _player.gold + reward.gold,
        essence: _player.essence + reward.essence,
      );

      final rewardedPlayer = _applyCreatureExp(
        player: updatedPlayer,
        creatureIds: creatureIds,
        gainedExp: reward.exp,
      );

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
    required List<String> creatureIds,
  }) {
    return claimNormalBattleReward(
      battleId: battleId,
      regionId: 'forest_outskirts',
      creatureIds: creatureIds,
    );
  }

  /// Menyimpan seluruh data permainan.
  Future<void> saveGame() async {
    await _saveService.savePlayer(_player);
  }

  /// Membatalkan timer ketika GameStateService tidak digunakan lagi.
  @override
  void dispose() {
    _eldenRingRuneExpiryTimer?.cancel();
    super.dispose();
  }
}
