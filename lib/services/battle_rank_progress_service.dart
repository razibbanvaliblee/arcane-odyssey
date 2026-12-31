
import '../models/battle_rank_progress.dart';

class BattleRankProgressService {
  BattleRankProgressService._();

  static const int requiredNormalBattleWins = 10;
  static const int requiredCreatureCount = 4;

  /// Memeriksa seluruh persyaratan unlock Battle Rank.
  static bool canUnlock({
    required bool reachedRegion3,
    required int normalBattleWins,
    required int ownedCreatureCount,
  }) {
    return reachedRegion3 &&
        normalBattleWins >= requiredNormalBattleWins &&
        ownedCreatureCount >= requiredCreatureCount;
  }

  /// Mengembalikan daftar persyaratan yang belum terpenuhi.
  static List<String> getMissingRequirements({
    required bool reachedRegion3,
    required int normalBattleWins,
    required int ownedCreatureCount,
  }) {
    final missing = <String>[];

    if (!reachedRegion3) {
      missing.add('Reach Region 3');
    }

    if (normalBattleWins < requiredNormalBattleWins) {
      missing.add(
        'Win ${requiredNormalBattleWins - normalBattleWins} '
        'more Normal Battles',
      );
    }

    if (ownedCreatureCount < requiredCreatureCount) {
      missing.add(
        'Obtain ${requiredCreatureCount - ownedCreatureCount} '
        'more creatures',
      );
    }

    return missing;
  }

  /// Membuka Battle Rank jika semua persyaratan terpenuhi.
  ///
  /// Setelah terbuka, Battle Rank tidak akan terkunci kembali.
  static BattleRankProgress unlockIfEligible({
    required BattleRankProgress progress,
    required bool reachedRegion3,
    required int normalBattleWins,
    required int ownedCreatureCount,
  }) {
    // Unlock bersifat permanen.
    if (progress.isUnlocked) {
      return progress;
    }

    final eligible = canUnlock(
      reachedRegion3: reachedRegion3,
      normalBattleWins: normalBattleWins,
      ownedCreatureCount: ownedCreatureCount,
    );

    if (!eligible) {
      return progress;
    }

    return progress.copyWith(
      isUnlocked: true,
      tier: 0,
      stars: 0,
      rankPoints: 0,
      highestTier: 0,
    );
  }

  /// Memeriksa apakah Battle Rank sudah terbuka.
  static bool isUnlocked(BattleRankProgress progress) {
    return progress.isUnlocked;
  }
}
