import '../models/player_model.dart';

class IdleService {
  static const int goldPerMinute = 1;
  static const int maxOfflineHours = 8;

  static const int maxOfflineMinutes = maxOfflineHours * 60;

  /// Menghitung Gold yang diperoleh selama pemain offline.
  int calculateOfflineGold({
    required DateTime lastActive,
    required DateTime currentTime,
  }) {
    if (currentTime.isBefore(lastActive)) {
      return 0;
    }

    final offlineDuration = currentTime.difference(lastActive);

    final offlineMinutes = offlineDuration.inMinutes.clamp(
      0,
      maxOfflineMinutes,
    );

    return offlineMinutes * goldPerMinute;
  }

  /// Memberikan Gold offline kepada pemain.
  Player claimOfflineGold({
    required Player player,
    required DateTime currentTime,
  }) {
    final earnedGold = calculateOfflineGold(
      lastActive: player.lastActive,
      currentTime: currentTime,
    );

    return player.copyWith(
      gold: player.gold + earnedGold,
      lastActive: currentTime,
    );
  }
}
