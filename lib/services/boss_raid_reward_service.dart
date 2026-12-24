import '../data/boss_raid_data.dart';
import '../models/boss_raid_model.dart';

class BossRaidRewardService {
  /// Mengambil reward berdasarkan level dan status clear.
  ///
  /// First Clear memberikan bonus 50%.
  /// Repeat Clear menggunakan reward normal.
  BossRaidReward? getReward({required int level, required bool isFirstClear}) {
    final raidLevel = BossRaidData.getLevel(level);

    if (raidLevel == null) {
      return null;
    }

    return isFirstClear ? raidLevel.firstClearReward : raidLevel.repeatReward;
  }

  /// Mengambil reward First Clear.
  BossRaidReward? getFirstClearReward(int level) {
    return getReward(level: level, isFirstClear: true);
  }

  /// Mengambil reward Repeat Clear.
  BossRaidReward? getRepeatClearReward(int level) {
    return getReward(level: level, isFirstClear: false);
  }
}
