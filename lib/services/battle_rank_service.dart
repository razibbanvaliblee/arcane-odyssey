
import '../models/battle_rank_progress.dart';

class BattleRankService {
  BattleRankService._();

  static const int minTier = 0;
  static const int maxTier = 18;
  static const int omniscientTier = 18;

  static const int starsPerDivision = 3;

  static const int omniscientWinRp = 10;
  static const int omniscientLossRp = 5;

  static const List<String> rankNames = [
    'Initiate',
    'Mystic',
    'Arcanist',
    'Dominion',
    'Eclipse',
    'Ascendant',
    'Omniscient',
  ];

  static const List<String> divisions = [
    'III',
    'II',
    'I',
  ];

  static String getRankName(int tier) {
    final safeTier = tier.clamp(minTier, maxTier);

    if (safeTier == omniscientTier) {
      return 'Omniscient';
    }

    return rankNames[safeTier ~/ 3];
  }

  static String getDivisionName(int tier) {
    final safeTier = tier.clamp(minTier, 17);

    if (safeTier == omniscientTier) {
      return '';
    }

    return divisions[safeTier % 3];
  }

  static String getTierDisplayName(int tier) {
    final rank = getRankName(tier);
    final division = getDivisionName(tier);

    if (division.isEmpty) return rank;

    return '$rank $division';
  }

  static bool isOmniscient(int tier) {
    return tier == omniscientTier;
  }

  static int getStarsRequired(int tier) {
    return isOmniscient(tier) ? 0 : starsPerDivision;
  }

  static bool hasProtection(BattleRankProgress progress) {
    return progress.hasProtectionForTier(progress.tier);
  }

  /// Mendaftarkan tier pertama kali dicapai.
  /// Setiap tier hanya memperoleh satu Rank Protection.
  static BattleRankProgress registerReachedTier(
    BattleRankProgress progress,
    int tier,
  ) {
    if (tier < minTier || tier > maxTier) {
      return progress;
    }

    final earned = List<int>.from(
      progress.earnedProtectionTiers,
    );

    if (!earned.contains(tier)) {
      earned.add(tier);
    }

    return progress.copyWith(
      earnedProtectionTiers: earned,
      highestTier: tier > progress.highestTier
          ? tier
          : progress.highestTier,
    );
  }

  /// Memproses kemenangan.
  static BattleRankProgress applyVictory(
    BattleRankProgress progress,
  ) {
    if (!progress.isUnlocked || progress.hasActiveMatch) {
      return progress;
    }

    var updated = progress.copyWith(
      wins: progress.wins + 1,
      currentWinStreak: progress.currentWinStreak + 1,
      bestWinStreak: _max(
        progress.bestWinStreak,
        progress.currentWinStreak + 1,
      ),
    );

    if (updated.tier == omniscientTier) {
      return updated.copyWith(
        rankPoints: updated.rankPoints + omniscientWinRp,
      );
    }

    var newStars = updated.stars + 1;

    if (newStars >= starsPerDivision) {
      newStars = 0;

      final newTier = updated.tier + 1;

      updated = updated.copyWith(
        tier: newTier,
        stars: newStars,
      );

      updated = registerReachedTier(updated, newTier);
    } else {
      updated = updated.copyWith(
        stars: newStars,
      );
    }

    return updated;
  }

  /// Memproses kekalahan.
  static BattleRankProgress applyDefeat(
    BattleRankProgress progress,
  ) {
    if (!progress.isUnlocked || progress.hasActiveMatch) {
      return progress;
    }

    var updated = progress.copyWith(
      losses: progress.losses + 1,
      currentWinStreak: 0,
    );

    if (updated.tier == omniscientTier) {
      return updated.copyWith(
        rankPoints: _max(
          0,
          updated.rankPoints - omniscientLossRp,
        ),
      );
    }

    if (updated.stars > 0) {
      return updated.copyWith(
        stars: updated.stars - 1,
      );
    }

    // Initiate III tidak dapat turun lebih rendah.
    if (updated.tier == minTier) {
      return updated;
    }

    // Rank Protection mencegah satu kali demosi.
    if (hasProtection(updated)) {
      final used = List<int>.from(
        updated.usedProtectionTiers,
      );

      used.add(updated.tier);

      return updated.copyWith(
        stars: 0,
        usedProtectionTiers: used,
      );
    }

    // Demosi satu tier.
    final newTier = updated.tier - 1;

    return updated.copyWith(
      tier: newTier,
      stars: starsPerDivision - 1,
    );
  }

  static int _max(int a, int b) {
    return a > b ? a : b;
  }
}
