
import '../models/player_model.dart';
import '../models/region_model.dart';

class RegionProgressService {
  int getNormalWins(Player player, String regionId) {
    return player.regionWins[regionId] ?? 0;
  }

  bool isRegionUnlocked(Player player, String regionId) {
    return player.unlockedRegions.contains(regionId);
  }

  bool isBossUnlocked(Player player, Region region) {
    return isRegionUnlocked(player, region.id) &&
        getNormalWins(player, region.id) >=
            region.winsRequiredForBoss;
  }

  bool isBossCleared(Player player, Region region) {
    return player.clearedBosses.contains(region.bossId);
  }

  /// Mencatat kemenangan Normal Battle.
  /// Progres maksimal dibatasi sesuai syarat membuka Boss.
  Player recordNormalWin({
    required Player player,
    required Region region,
  }) {
    if (!isRegionUnlocked(player, region.id)) {
      return player;
    }

    final currentWins = getNormalWins(player, region.id);

    if (currentWins >= region.winsRequiredForBoss) {
      return player;
    }

    final updatedWins = Map<String, int>.from(player.regionWins);

    updatedWins[region.id] = currentWins + 1;

    return player.copyWith(
      regionWins: updatedWins,
    );
  }

  /// Mencatat kemenangan Boss pertama kali.
  /// Kemenangan pertama membuka Region berikutnya.
  Player recordBossClear({
    required Player player,
    required Region region,
  }) {
    if (!isBossUnlocked(player, region) ||
        isBossCleared(player, region)) {
      return player;
    }

    final updatedBosses = List<String>.from(
      player.clearedBosses,
    );

    updatedBosses.add(region.bossId);

    final updatedRegions = List<String>.from(
      player.unlockedRegions,
    );

    final nextRegionId = region.nextRegionId;

    if (nextRegionId != null &&
        !updatedRegions.contains(nextRegionId)) {
      updatedRegions.add(nextRegionId);
    }

    return player.copyWith(
      clearedBosses: updatedBosses,
      unlockedRegions: updatedRegions,
    );
  }
}
