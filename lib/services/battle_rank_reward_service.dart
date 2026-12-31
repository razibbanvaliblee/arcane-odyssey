
import '../models/battle_rank_progress.dart';

class BattleRankReward {
  final int gold;
  final int essence;

  const BattleRankReward({
    required this.gold,
    required this.essence,
  });
}

class BattleRankMilestoneReward {
  final int tier;
  final int gold;
  final int essence;
  final String emblemId;

  const BattleRankMilestoneReward({
    required this.tier,
    required this.gold,
    required this.essence,
    required this.emblemId,
  });
}

class BattleRankRewardService {
  BattleRankRewardService._();

  static const Map<int, BattleRankReward> _victoryRewards = {
    0: BattleRankReward(gold: 2000, essence: 20),
    1: BattleRankReward(gold: 3000, essence: 30),
    2: BattleRankReward(gold: 4000, essence: 40),
    3: BattleRankReward(gold: 5000, essence: 50),
    4: BattleRankReward(gold: 6000, essence: 60),
    5: BattleRankReward(gold: 7000, essence: 70),
    6: BattleRankReward(gold: 8000, essence: 80),
  };

  static const Map<int, BattleRankReward> _defeatRewards = {
    0: BattleRankReward(gold: 500, essence: 0),
    1: BattleRankReward(gold: 750, essence: 0),
    2: BattleRankReward(gold: 1000, essence: 0),
    3: BattleRankReward(gold: 1500, essence: 0),
  };

  /// Reward pertandingan berdasarkan rank sebelum match dimulai.
  static BattleRankReward getMatchReward({
    required int tierBefore,
    required bool isVictory,
  }) {
    final safeTier = tierBefore.clamp(0, 18);

    if (isVictory) {
      if (safeTier == 18) {
        return _victoryRewards[6]!;
      }

      final rankIndex = safeTier ~/ 3;
      return _victoryRewards[rankIndex]!;
    }

    if (safeTier == 18) {
      return _defeatRewards[3]!;
    }

    if (safeTier <= 5) {
      return _defeatRewards[0]!;
    }

    if (safeTier <= 11) {
      return _defeatRewards[1]!;
    }

    return _defeatRewards[2]!;
  }

  /// Milestone hanya diberikan ketika pertama kali mencapai rank.
  /// Tier milestone: 3, 6, 9, 12, 15, 18.
  static BattleRankMilestoneReward? getMilestoneReward(
    int tier,
  ) {
    switch (tier) {
      case 3:
        return const BattleRankMilestoneReward(
          tier: 3,
          gold: 3000,
          essence: 30,
          emblemId: 'mystic_emblem',
        );

      case 6:
        return const BattleRankMilestoneReward(
          tier: 6,
          gold: 5000,
          essence: 50,
          emblemId: 'arcanist_emblem',
        );

      case 9:
        return const BattleRankMilestoneReward(
          tier: 9,
          gold: 7500,
          essence: 75,
          emblemId: 'dominion_emblem',
        );

      case 12:
        return const BattleRankMilestoneReward(
          tier: 12,
          gold: 10000,
          essence: 100,
          emblemId: 'eclipse_emblem',
        );

      case 15:
        return const BattleRankMilestoneReward(
          tier: 15,
          gold: 15000,
          essence: 150,
          emblemId: 'ascendant_emblem',
        );

      case 18:
        return const BattleRankMilestoneReward(
          tier: 18,
          gold: 25000,
          essence: 250,
          emblemId: 'omniscient_emblem',
        );

      default:
        return null;
    }
  }

  /// Mengecek apakah milestone sudah pernah diklaim.
  static bool hasClaimedMilestone(
    BattleRankProgress progress,
    int tier,
  ) {
    return progress.claimedRankRewards.contains(tier);
  }

  /// Menandai milestone sebagai sudah diklaim.
  ///
  /// Pemanggilan metode ini harus dilakukan dalam transaksi
  /// penyelesaian pertandingan bersama pemberian reward.
  static BattleRankProgress markMilestoneClaimed(
    BattleRankProgress progress,
    int tier,
  ) {
    final reward = getMilestoneReward(tier);

    if (reward == null || hasClaimedMilestone(progress, tier)) {
      return progress;
    }

    final claimed = List<int>.from(
      progress.claimedRankRewards,
    );

    claimed.add(tier);

    return progress.copyWith(
      claimedRankRewards: claimed,
    );
  }

  /// Reward milestone hanya tersedia jika belum pernah diklaim.
  static BattleRankMilestoneReward? getUnclaimedMilestoneReward(
    BattleRankProgress progress,
    int tier,
  ) {
    if (hasClaimedMilestone(progress, tier)) {
      return null;
    }

    return getMilestoneReward(tier);
  }
}
