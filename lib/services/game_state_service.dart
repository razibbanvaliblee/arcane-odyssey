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
import '../models/boss_raid_model.dart';

import 'save_service.dart';
import 'summon_service.dart';
import 'limited_summon_service.dart';
import 'battle_reward_service.dart';
import 'shop_service.dart';
import 'region_progress_service.dart';
import 'creature_progression_service.dart';
import 'boss_raid_progress_service.dart';
import 'boss_raid_reward_service.dart';
import '../models/nexus_exchange_model.dart';
import '../models/abyssal_exchange_model.dart';
import '../data/boss_raid_data.dart';
import '../models/battle_rank_match_record.dart';
import 'battle_rank_service.dart';
import 'battle_rank_progress_service.dart';
import 'battle_rank_reward_service.dart';
import '../models/battle_rank_active_match.dart';

class GameStateService extends ChangeNotifier {
  Player _player;

  final SaveService _saveService;
  final SummonService _summonService;
  final LimitedSummonService _limitedSummonService;
  final BattleRewardService _battleRewardService;
  final ShopService _shopService;
  final RegionProgressService _regionProgressService;
  final BossRaidProgressService _bossRaidProgressService;
  final BossRaidRewardService _bossRaidRewardService;

  final Set<String> _claimedBattleIds = {};
  final Set<String> _processingBattleIds = {};

  bool _isCreatureLevelUpgradeInProgress = false;

  /// Mengurutkan proses klaim Boss Raid agar First Clear aman.
  Future<void> _bossRaidClaimQueue = Future<void>.value();

  Timer? _eldenRingRuneExpiryTimer;

  GameStateService({
    required Player initialPlayer,
    SaveService? saveService,
    SummonService? summonService,
    LimitedSummonService? limitedSummonService,
    BattleRewardService? battleRewardService,
    ShopService? shopService,
    RegionProgressService? regionProgressService,
    BossRaidProgressService? bossRaidProgressService,
    BossRaidRewardService? bossRaidRewardService,
  }) : _player = initialPlayer,
       _saveService = saveService ?? SaveService(),
       _summonService = summonService ?? SummonService(),
       _limitedSummonService = limitedSummonService ?? LimitedSummonService(),
       _battleRewardService = battleRewardService ?? BattleRewardService(),
       _shopService = shopService ?? ShopService(),
       _regionProgressService =
           regionProgressService ?? RegionProgressService(),
       _bossRaidProgressService =
           bossRaidProgressService ?? BossRaidProgressService(),
       _bossRaidRewardService =
           bossRaidRewardService ?? BossRaidRewardService() {
    _scheduleEldenRingRuneExpiry();
  }

  Player get player => _player;

  // ============================================================
  // BOSS RAID PROGRESS
  // ============================================================

  /// Memeriksa apakah Boss Raid sudah terbuka.
  bool get isBossRaidUnlocked {
    return _bossRaidProgressService.isBossRaidUnlocked(_player);
  }

  /// Mendapatkan level Boss Raid tertinggi yang pernah diselesaikan.
  int get highestBossRaidLevelCleared {
    return _bossRaidProgressService.getHighestClearedLevel(_player);
  }

  /// Mendapatkan jumlah level Boss Raid yang sudah diselesaikan.
  int get bossRaidClearedLevelCount {
    return _bossRaidProgressService.getClearedLevelCount(_player);
  }

  /// Mendapatkan level Boss Raid berikutnya yang tersedia.
  int? get nextBossRaidLevel {
    return _bossRaidProgressService.getNextAvailableLevel(_player);
  }

  /// Memeriksa apakah level Boss Raid dapat dimainkan.
  bool isBossRaidLevelUnlocked(int level) {
    return _bossRaidProgressService.isLevelUnlocked(
      player: _player,
      level: level,
    );
  }

  /// Memeriksa apakah level Boss Raid sudah pernah diselesaikan.
  bool isBossRaidLevelCleared(int level) {
    return _bossRaidProgressService.isLevelCleared(
      player: _player,
      level: level,
    );
  }

  /// Mengambil data level Boss Raid yang dapat dimainkan.
  BossRaidLevel? getBossRaidLevel(int level) {
    return _bossRaidProgressService.getAvailableLevel(
      player: _player,
      level: level,
    );
  }

  /// Menukar Nexus Token dengan creature Shattered Nexus.
  Future<void> exchangeNexusCreature(NexusExchangeReward reward) async {
    final updatedPlayer = _shopService.exchangeNexusCreature(_player, reward);

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();
  }

  /// Menukar Abyssal Core dengan creature eksklusif Abyssal Kingdom.
  Future<void> exchangeAbyssalCreature(AbyssalExchangeReward reward) async {
    final creature = reward.creature;
    final cost = reward.abyssalCoreCost;

    if (cost <= 0) {
      throw StateError('Biaya Abyssal Core tidak valid.');
    }

    if ((_player.creatureCollection[creature.id] ?? 0) > 0) {
      throw StateError('${creature.name} sudah dimiliki.');
    }

    if (_player.abyssalCore < cost) {
      throw StateError('Abyssal Core tidak mencukupi.');
    }

    final updatedCollection = Map<String, int>.from(_player.creatureCollection);

    updatedCollection[creature.id] = 1;

    final updatedPlayer = _player.copyWith(
      abyssalCore: _player.abyssalCore - cost,
      creatureCollection: updatedCollection,
    );

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();
  }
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

  // ============================================================
  // REGION PROGRESS
  // ============================================================

  /// Mencatat kemenangan Normal Battle pada Region tertentu.
  Future<bool> recordRegionNormalWin({required String regionId}) async {
    final region = RegionData.findById(regionId);

    if (region == null) return false;

    final regionUpdatedPlayer = _regionProgressService.recordNormalWin(
      player: _player,
      region: region,
    );

    if (identical(regionUpdatedPlayer, _player)) {
      return false;
    }

    final normalBattleWins = regionUpdatedPlayer.regionWins.values.fold<int>(
      0,
      (total, wins) => total + wins,
    );

    final battleRankProgress = BattleRankProgressService.unlockIfEligible(
      progress: regionUpdatedPlayer.battleRankProgress,
      reachedRegion3: regionUpdatedPlayer.unlockedRegions.contains(
        'frozen_abyss',
      ),
      normalBattleWins: normalBattleWins,
      ownedCreatureCount: regionUpdatedPlayer.creatureCollection.length,
    );

    final updatedPlayer = regionUpdatedPlayer.copyWith(
      battleRankProgress: battleRankProgress,
    );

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

  /// Biaya Gold upgrade creature untuk level berikutnya.
  int getCreatureLevelUpGoldCost(int currentLevel) {
    return CreatureProgressionService.goldCostForNextLevel(currentLevel);
  }

  /// Biaya Essence upgrade creature untuk level berikutnya.
  int getCreatureLevelUpEssenceCost(int currentLevel) {
    return CreatureProgressionService.essenceCostForNextLevel(currentLevel);
  }

  Future<bool> startBattleRankMatch({
    required BattleRankActiveMatch activeMatch,
  }) async {
    final progress = _player.battleRankProgress;

    if (!progress.isUnlocked ||
        progress.hasActiveMatch ||
        progress.processedMatchIds.contains(activeMatch.matchId)) {
      return false;
    }

    final updatedPlayer = _player.copyWith(
      battleRankProgress: progress.copyWith(activeMatch: activeMatch),
    );

    await _saveService.savePlayer(updatedPlayer);

    _player = updatedPlayer;
    notifyListeners();

    return true;
  }

  /// Upgrade creature satu level menggunakan Gold dan Essence.
  ///
  /// Level 1-200 tetap menggunakan EXP battle.
  /// Level 201-250 menggunakan resource.
  /// Upgrade creature satu level menggunakan Gold dan Essence.
  /// Mencegah transaksi upgrade berjalan bersamaan.
  Future<bool> upgradeCreatureLevel(String creatureId) async {
    if (_isCreatureLevelUpgradeInProgress) return false;

    _isCreatureLevelUpgradeInProgress = true;

    try {
      if ((_player.creatureCollection[creatureId] ?? 0) <= 0) {
        return false;
      }

      final currentLevel = _player.creatureLevels[creatureId] ?? 1;

      if (currentLevel < 200 || currentLevel >= 250) {
        return false;
      }

      final goldCost = getCreatureLevelUpGoldCost(currentLevel);
      final essenceCost = getCreatureLevelUpEssenceCost(currentLevel);

      if (_player.gold < goldCost || _player.essence < essenceCost) {
        return false;
      }

      final updatedLevels = Map<String, int>.from(_player.creatureLevels);

      final updatedExp = Map<String, int>.from(_player.creatureExp);

      updatedLevels[creatureId] = currentLevel + 1;
      updatedExp[creatureId] = 0;

      final updatedPlayer = _player.copyWith(
        gold: _player.gold - goldCost,
        essence: _player.essence - essenceCost,
        creatureLevels: updatedLevels,
        creatureExp: updatedExp,
      );

      // Simpan terlebih dahulu.
      // Jika save gagal, _player belum berubah.
      await _saveService.savePlayer(updatedPlayer);

      _player = updatedPlayer;
      notifyListeners();

      return true;
    } finally {
      _isCreatureLevelUpgradeInProgress = false;
    }
  }

  // ============================================================
  // CREATURE EXP PROGRESSION
  // ============================================================

  /// Memberikan EXP kepada creature yang mengikuti battle.
  ///
  /// Level dan EXP disimpan berdasarkan Creature ID.
  /// Duplicate creature dengan ID sama berbagi progression.
  /// EXP battle hanya berlaku sampai level 200.
  /// Level 201-250 menggunakan upgrade Gold dan Essence.
  Player _applyCreatureExp({
    required Player player,
    required List<String> creatureIds,
    required int gainedExp,
  }) {
    final levels = Map<String, int>.from(player.creatureLevels);
    final expMap = Map<String, int>.from(player.creatureExp);

    for (final creatureId in creatureIds.toSet()) {
      final currentLevel = levels[creatureId] ?? 1;

      // Level 200 ke atas tidak menerima EXP battle.
      // Jangan sampai level 201-250 turun kembali ke 200.
      if (currentLevel >= CreatureProgressionService.expMaxLevel) {
        continue;
      }

      final result = CreatureProgressionService.addExp(
        currentLevel: currentLevel,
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

  // ============================================================
  // REGIONAL BOSS REWARD
  // ============================================================

  /// Mengklaim reward kemenangan Boss Region.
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
        nexusTokens: updatedPlayer.nexusTokens + reward.nexusTokens,
        abyssalCore: updatedPlayer.abyssalCore + reward.abyssalCore,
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

  // ============================================================
  // BOSS RAID REWARD
  // ============================================================

  /// Mengklaim reward kemenangan Boss Raid.
  ///
  /// First Clear menggunakan reward khusus setiap level.
  /// Repeat Clear menggunakan reward normal.
  /// Empat anggota tim mendapatkan EXP penuh.
  /// Battle ID disimpan permanen untuk mencegah klaim ulang.
  /// Semua klaim Boss Raid diproses secara berurutan.
  Future<BossRaidReward?> claimBossRaidReward({
    required String battleId,
    required int raidLevel,
    required List<String> creatureIds,
  }) async {
    // Antrekan klaim agar pemeriksaan First Clear tidak berjalan
    // bersamaan dengan klaim Boss Raid lainnya.
    final previousClaim = _bossRaidClaimQueue;
    final claimFinished = Completer<void>();

    _bossRaidClaimQueue = claimFinished.future;

    await previousClaim;

    try {
      final normalizedBattleId = battleId.trim();

      // Validasi identitas battle.
      if (normalizedBattleId.isEmpty ||
          _claimedBattleIds.contains(normalizedBattleId) ||
          _player.claimedBossRaidBattleIds.contains(normalizedBattleId) ||
          _processingBattleIds.contains(normalizedBattleId)) {
        return null;
      }

      // Validasi rentang level Boss Raid.
      if (raidLevel < 1 || raidLevel > BossRaidData.totalLevels) {
        return null;
      }

      // Validasi empat creature yang mengikuti battle.
      if (!_hasValidBattleTeam(creatureIds)) {
        return null;
      }

      // Pastikan level sudah terbuka.
      if (!_bossRaidProgressService.isLevelUnlocked(
        player: _player,
        level: raidLevel,
      )) {
        return null;
      }

      // Status First Clear dihitung setelah klaim sebelumnya selesai.
      final isFirstClear = _bossRaidProgressService.isFirstClear(
        player: _player,
        level: raidLevel,
      );

      final reward = _bossRaidRewardService.getReward(
        level: raidLevel,
        isFirstClear: isFirstClear,
      );

      if (reward == null) {
        return null;
      }

      _processingBattleIds.add(normalizedBattleId);

      try {
        // Catat progress level.
        final updatedPlayer = _bossRaidProgressService.recordLevelClear(
          player: _player,
          level: raidLevel,
        );

        // Tambahkan reward dan simpan identitas battle.
        final playerWithReward = updatedPlayer.copyWith(
          gold: updatedPlayer.gold + reward.gold,
          essence: updatedPlayer.essence + reward.essence,
          claimedBossRaidBattleIds: [
            ...updatedPlayer.claimedBossRaidBattleIds,
            normalizedBattleId,
          ],
        );

        // Berikan EXP kepada seluruh creature dalam tim.
        final rewardedPlayer = _applyCreatureExp(
          player: playerWithReward,
          creatureIds: creatureIds,
          gainedExp: reward.creatureExp,
        );

        // Simpan seluruh perubahan sebelum memperbarui state.
        await _saveService.savePlayer(rewardedPlayer);

        _player = rewardedPlayer;
        _claimedBattleIds.add(normalizedBattleId);

        notifyListeners();

        return reward;
      } finally {
        _processingBattleIds.remove(normalizedBattleId);
      }
    } finally {
      // Lepaskan antrean agar klaim berikutnya dapat diproses.
      claimFinished.complete();
    }
  }

  // ============================================================
  // NORMAL BATTLE REWARD
  // ============================================================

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
        nexusTokens: _player.nexusTokens + reward.nexusTokens,
        abyssalCore: _player.abyssalCore + reward.abyssalCore,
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

  // ============================================================
  // BATTLE RANK SETTLEMENT
  // ============================================================

  /// Menyelesaikan pertandingan Battle Rank.
  ///
  /// Rank, reward, milestone, match history, processed ID,
  /// dan active match diperbarui dalam satu transaksi Player.
  ///
  /// Jika save gagal, _player tidak berubah.
  Future<BattleRankMatchRecord?> settleBattleRankMatch({
    required String matchId,
    required bool isVictory,
  }) async {
    final normalizedMatchId = matchId.trim();

    if (normalizedMatchId.isEmpty ||
        _processingBattleIds.contains(normalizedMatchId)) {
      return null;
    }

    final currentProgress = _player.battleRankProgress;

    // Cegah match yang sama diproses lebih dari sekali.
    if (currentProgress.processedMatchIds.contains(normalizedMatchId)) {
      return null;
    }

    // Harus ada pertandingan aktif yang sesuai.
    final activeMatch = currentProgress.activeMatch;

    if (activeMatch == null || activeMatch.matchId != normalizedMatchId) {
      return null;
    }

    if (!currentProgress.isUnlocked) {
      return null;
    }

    _processingBattleIds.add(normalizedMatchId);

    try {
      final tierBefore = currentProgress.tier;
      final starsBefore = currentProgress.stars;
      final rankPointsBefore = currentProgress.rankPoints;

      // Reward pertandingan mengikuti rank sebelum match.
      final matchReward = BattleRankRewardService.getMatchReward(
        tierBefore: tierBefore,
        isVictory: isVictory,
      );

      // Hapus active match sebelum memanggil BattleRankService,
      // karena applyVictory/applyDefeat menolak progress
      // yang masih memiliki active match.
      var progress = currentProgress.copyWith(clearActiveMatch: true);

      // Terapkan hasil pertandingan.
      progress = isVictory
          ? BattleRankService.applyVictory(progress)
          : BattleRankService.applyDefeat(progress);

      final tierAfter = progress.tier;

      // Periksa milestone rank yang baru dicapai.
      BattleRankMilestoneReward? milestoneReward;

      if (isVictory && tierAfter > tierBefore) {
        for (var tier = tierBefore + 1; tier <= tierAfter; tier++) {
          final reward = BattleRankRewardService.getUnclaimedMilestoneReward(
            progress,
            tier,
          );

          if (reward != null) {
            milestoneReward = reward;

            progress = BattleRankRewardService.markMilestoneClaimed(
              progress,
              tier,
            );
          }
        }
      }

      // Buat riwayat pertandingan.
      final record = BattleRankMatchRecord(
        matchId: normalizedMatchId,
        botName: activeMatch.botName,
        botTier: activeMatch.botTier,
        result: isVictory ? 'victory' : 'defeat',
        tierBefore: tierBefore,
        tierAfter: tierAfter,
        starsBefore: starsBefore,
        starsAfter: progress.stars,
        rankPointsBefore: rankPointsBefore,
        rankPointsAfter: progress.rankPoints,
        goldEarned: matchReward.gold + (milestoneReward?.gold ?? 0),
        essenceEarned: matchReward.essence + (milestoneReward?.essence ?? 0),
        timestamp: DateTime.now(),
      );

      // Riwayat maksimal 20 pertandingan terbaru.
      final updatedHistory = [record, ...progress.matchHistory];

      if (updatedHistory.length > 20) {
        updatedHistory.removeRange(20, updatedHistory.length);
      }

      // Tandai match sudah diproses.
      final processedMatchIds = [
        ...progress.processedMatchIds,
        normalizedMatchId,
      ];

      progress = progress.copyWith(
        matchHistory: updatedHistory,
        processedMatchIds: processedMatchIds,
      );

      // Siapkan Player final.
      final updatedPlayer = _player.copyWith(
        gold: _player.gold + record.goldEarned,
        essence: _player.essence + record.essenceEarned,
        battleRankProgress: progress,
      );

      // Simpan semua perubahan dalam satu operasi.
      // Jika save gagal, _player belum berubah.
      await _saveService.savePlayer(updatedPlayer);

      _player = updatedPlayer;

      notifyListeners();

      return record;
    } finally {
      _processingBattleIds.remove(normalizedMatchId);
    }
  }

  // ============================================================
  // SAVE GAME
  // ============================================================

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
