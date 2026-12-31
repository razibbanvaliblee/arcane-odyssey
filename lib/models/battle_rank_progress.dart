
import 'battle_rank_active_match.dart';
import 'battle_rank_match_record.dart';

class BattleRankProgress {
  final bool isUnlocked;

  // Tier 0–17: Initiate III sampai Ascendant I.
  // Tier 18: Omniscient.
  final int tier;

  final int stars;
  final int rankPoints;

  final int wins;
  final int losses;

  final int currentWinStreak;
  final int bestWinStreak;

  // Highest tier yang pernah dicapai.
  final int highestTier;

  // Perlindungan hanya bisa didapat sekali per tier.
  final List<int> earnedProtectionTiers;
  final List<int> usedProtectionTiers;

  // Rank yang milestone reward-nya sudah diklaim.
  final List<int> claimedRankRewards;

  final List<BattleRankMatchRecord> matchHistory;

  // Mencegah hasil pertandingan diproses dua kali.
  final List<String> processedMatchIds;

  final BattleRankActiveMatch? activeMatch;

  const BattleRankProgress({
    this.isUnlocked = false,
    this.tier = 0,
    this.stars = 0,
    this.rankPoints = 0,
    this.wins = 0,
    this.losses = 0,
    this.currentWinStreak = 0,
    this.bestWinStreak = 0,
    this.highestTier = 0,
    this.earnedProtectionTiers = const [],
    this.usedProtectionTiers = const [],
    this.claimedRankRewards = const [],
    this.matchHistory = const [],
    this.processedMatchIds = const [],
    this.activeMatch,
  });

  int get totalMatches => wins + losses;

  double get winRate {
    if (totalMatches == 0) return 0;

    return wins / totalMatches * 100;
  }

  bool get isOmniscient => tier == 18;

  bool get hasActiveMatch => activeMatch != null;

  bool hasProtectionForTier(int tier) {
    return earnedProtectionTiers.contains(tier) &&
        !usedProtectionTiers.contains(tier);
  }

  BattleRankProgress copyWith({
    bool? isUnlocked,
    int? tier,
    int? stars,
    int? rankPoints,
    int? wins,
    int? losses,
    int? currentWinStreak,
    int? bestWinStreak,
    int? highestTier,
    List<int>? earnedProtectionTiers,
    List<int>? usedProtectionTiers,
    List<int>? claimedRankRewards,
    List<BattleRankMatchRecord>? matchHistory,
    List<String>? processedMatchIds,
    BattleRankActiveMatch? activeMatch,
    bool clearActiveMatch = false,
  }) {
    return BattleRankProgress(
      isUnlocked: isUnlocked ?? this.isUnlocked,
      tier: tier ?? this.tier,
      stars: stars ?? this.stars,
      rankPoints: rankPoints ?? this.rankPoints,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      currentWinStreak:
          currentWinStreak ?? this.currentWinStreak,
      bestWinStreak: bestWinStreak ?? this.bestWinStreak,
      highestTier: highestTier ?? this.highestTier,
      earnedProtectionTiers:
          earnedProtectionTiers ?? this.earnedProtectionTiers,
      usedProtectionTiers:
          usedProtectionTiers ?? this.usedProtectionTiers,
      claimedRankRewards:
          claimedRankRewards ?? this.claimedRankRewards,
      matchHistory: matchHistory ?? this.matchHistory,
      processedMatchIds:
          processedMatchIds ?? this.processedMatchIds,
      activeMatch:
          clearActiveMatch ? null : activeMatch ?? this.activeMatch,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isUnlocked': isUnlocked,
      'tier': tier,
      'stars': stars,
      'rankPoints': rankPoints,
      'wins': wins,
      'losses': losses,
      'currentWinStreak': currentWinStreak,
      'bestWinStreak': bestWinStreak,
      'highestTier': highestTier,
      'earnedProtectionTiers': earnedProtectionTiers,
      'usedProtectionTiers': usedProtectionTiers,
      'claimedRankRewards': claimedRankRewards,
      'matchHistory': matchHistory.map((e) => e.toJson()).toList(),
      'processedMatchIds': processedMatchIds,
      'activeMatch': activeMatch?.toJson(),
    };
  }

  factory BattleRankProgress.fromJson(
    Map<String, dynamic> json,
  ) {
    final history = json['matchHistory'] as List? ?? [];

    final activeMatchJson = json['activeMatch'];

    return BattleRankProgress(
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      tier: (json['tier'] as num?)?.toInt() ?? 0,
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      rankPoints: (json['rankPoints'] as num?)?.toInt() ?? 0,
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      losses: (json['losses'] as num?)?.toInt() ?? 0,
      currentWinStreak:
          (json['currentWinStreak'] as num?)?.toInt() ?? 0,
      bestWinStreak:
          (json['bestWinStreak'] as num?)?.toInt() ?? 0,
      highestTier:
          (json['highestTier'] as num?)?.toInt() ?? 0,
      earnedProtectionTiers:
          _parseIntList(json['earnedProtectionTiers']),
      usedProtectionTiers:
          _parseIntList(json['usedProtectionTiers']),
      claimedRankRewards:
          _parseIntList(json['claimedRankRewards']),
      matchHistory: history
          .whereType<Map>()
          .map(
            (e) => BattleRankMatchRecord.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
      processedMatchIds:
          (json['processedMatchIds'] as List? ?? [])
              .whereType<String>()
              .toList(),
      activeMatch: activeMatchJson is Map
          ? BattleRankActiveMatch.fromJson(
              Map<String, dynamic>.from(activeMatchJson),
            )
          : null,
    );
  }

  static List<int> _parseIntList(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<num>()
        .map((e) => e.toInt())
        .toList();
  }
}
