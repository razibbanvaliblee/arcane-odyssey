import '../data/boss_raid_data.dart';
import '../models/boss_raid_model.dart';
import '../models/player_model.dart';

class BossRaidProgressService {
  /// ID boss Region 6: Sylvarion.
  static const String unlockBossId = 'boss_autumn_001';

  /// Boss Raid terbuka setelah Sylvarion dikalahkan.
  bool isBossRaidUnlocked(Player player) {
    return player.clearedBosses.contains(unlockBossId);
  }

  /// Mengambil level tertinggi yang sudah diselesaikan.
  int getHighestClearedLevel(Player player) {
    return player.highestBossRaidLevelCleared;
  }

  /// Memeriksa apakah suatu level sudah terbuka.
  bool isLevelUnlocked({required Player player, required int level}) {
    if (!isBossRaidUnlocked(player)) {
      return false;
    }

    return BossRaidData.isLevelUnlocked(
      level: level,
      highestClearedLevel: getHighestClearedLevel(player),
    );
  }

  /// Memeriksa apakah suatu level pernah diselesaikan.
  bool isLevelCleared({required Player player, required int level}) {
    return BossRaidData.isLevelCleared(
      level: level,
      highestClearedLevel: getHighestClearedLevel(player),
    );
  }

  /// Memeriksa apakah kemenangan merupakan First Clear.
  bool isFirstClear({required Player player, required int level}) {
    return isLevelUnlocked(player: player, level: level) &&
        !isLevelCleared(player: player, level: level);
  }

  /// Mencatat kemenangan Boss Raid.
  ///
  /// Hanya level yang sudah terbuka yang dapat dicatat.
  /// Progress tidak akan mundur ketika pemain mengulang level.
  Player recordLevelClear({required Player player, required int level}) {
    if (!isLevelUnlocked(player: player, level: level)) {
      return player;
    }

    final currentHighest = getHighestClearedLevel(player);

    if (level <= currentHighest) {
      return player;
    }

    return player.copyWith(highestBossRaidLevelCleared: level);
  }

  /// Mengambil jumlah level yang sudah diselesaikan.
  int getClearedLevelCount(Player player) {
    final highest = getHighestClearedLevel(player);

    return highest.clamp(0, BossRaidData.totalLevels);
  }

  /// Mengambil level berikutnya yang tersedia.
  int? getNextAvailableLevel(Player player) {
    if (!isBossRaidUnlocked(player)) {
      return null;
    }

    final nextLevel = getHighestClearedLevel(player) + 1;

    if (nextLevel > BossRaidData.totalLevels) {
      return null;
    }

    return nextLevel;
  }

  /// Mengambil konfigurasi level jika level sudah terbuka.
  BossRaidLevel? getAvailableLevel({
    required Player player,
    required int level,
  }) {
    if (!isLevelUnlocked(player: player, level: level)) {
      return null;
    }

    return BossRaidData.getLevel(level);
  }
}
