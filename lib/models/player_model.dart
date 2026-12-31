import 'battle_rank_progress.dart';

class Player {
  final String playerName;
  final int gold;
  final int essence;
  final int totalSummons;
  final int epicPity;
  final int legendaryPity;
  final int luckLevel;
  final Map<String, int> creatureCollection;
  final List<String> savedLineup;
  final DateTime lastActive;
  final BattleRankProgress battleRankProgress;

  // Creature Level & EXP progression.
  final Map<String, int> creatureLevels;
  final Map<String, int> creatureExp;

  // Battle Regions progression.
  final Map<String, int> regionWins;
  final List<String> unlockedRegions;
  final List<String> clearedBosses;

  // Limited Event progression.
  final int eventTickets;
  final Map<String, int> eventTokens;
  final Map<String, int> eventSummons;

  // Shattered Nexus progression.
  final int nexusTokens;

  // Abyssal Kingdom progression.
  final int abyssalCore;

  // Boss Raid progression.
  final int highestBossRaidLevelCleared;
  final List<String> claimedBossRaidBattleIds;

  Player({
    this.playerName = 'Summoner',
    this.gold = 1000,
    this.essence = 0,
    this.totalSummons = 0,
    this.epicPity = 0,
    this.legendaryPity = 0,
    this.luckLevel = 0,
    this.creatureCollection = const {},
    this.savedLineup = const [],
    required this.lastActive,
    this.creatureLevels = const {},
    this.creatureExp = const {},
    this.regionWins = const {},
    this.unlockedRegions = const ['forest_outskirts'],
    this.clearedBosses = const [],
    this.eventTickets = 0,
    this.eventTokens = const {},
    this.eventSummons = const {},
    this.nexusTokens = 0,
    this.abyssalCore = 0,
    this.highestBossRaidLevelCleared = 0,
    this.claimedBossRaidBattleIds = const [],
    this.battleRankProgress = const BattleRankProgress(),
  });

  Player copyWith({
    String? playerName,
    int? gold,
    int? essence,
    int? totalSummons,
    int? epicPity,
    int? legendaryPity,
    int? luckLevel,
    Map<String, int>? creatureCollection,
    List<String>? savedLineup,
    DateTime? lastActive,
    Map<String, int>? creatureLevels,
    Map<String, int>? creatureExp,
    Map<String, int>? regionWins,
    List<String>? unlockedRegions,
    List<String>? clearedBosses,
    int? eventTickets,
    Map<String, int>? eventTokens,
    Map<String, int>? eventSummons,
    int? nexusTokens,
    int? abyssalCore,
    int? highestBossRaidLevelCleared,
    List<String>? claimedBossRaidBattleIds,
    BattleRankProgress? battleRankProgress,
  }) {
    return Player(
      playerName: playerName ?? this.playerName,
      gold: gold ?? this.gold,
      essence: essence ?? this.essence,
      totalSummons: totalSummons ?? this.totalSummons,
      epicPity: epicPity ?? this.epicPity,
      legendaryPity: legendaryPity ?? this.legendaryPity,
      luckLevel: luckLevel ?? this.luckLevel,
      creatureCollection: creatureCollection ?? this.creatureCollection,
      savedLineup: savedLineup ?? this.savedLineup,
      lastActive: lastActive ?? this.lastActive,
      creatureLevels: creatureLevels ?? this.creatureLevels,
      creatureExp: creatureExp ?? this.creatureExp,
      regionWins: regionWins ?? this.regionWins,
      unlockedRegions: unlockedRegions ?? this.unlockedRegions,
      clearedBosses: clearedBosses ?? this.clearedBosses,
      eventTickets: eventTickets ?? this.eventTickets,
      eventTokens: eventTokens ?? this.eventTokens,
      eventSummons: eventSummons ?? this.eventSummons,
      nexusTokens: nexusTokens ?? this.nexusTokens,
      abyssalCore: abyssalCore ?? this.abyssalCore,
      highestBossRaidLevelCleared:
          highestBossRaidLevelCleared ?? this.highestBossRaidLevelCleared,
      claimedBossRaidBattleIds:
          claimedBossRaidBattleIds ?? this.claimedBossRaidBattleIds,
      battleRankProgress: battleRankProgress ?? this.battleRankProgress,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'playerName': playerName,
      'gold': gold,
      'essence': essence,
      'totalSummons': totalSummons,
      'epicPity': epicPity,
      'legendaryPity': legendaryPity,
      'luckLevel': luckLevel,
      'creatureCollection': creatureCollection,
      'savedLineup': savedLineup,
      'lastActive': lastActive.toIso8601String(),
      'creatureLevels': creatureLevels,
      'creatureExp': creatureExp,
      'regionWins': regionWins,
      'unlockedRegions': unlockedRegions,
      'clearedBosses': clearedBosses,
      'eventTickets': eventTickets,
      'eventTokens': eventTokens,
      'eventSummons': eventSummons,
      'nexusTokens': nexusTokens,
      'abyssalCore': abyssalCore,
      'highestBossRaidLevelCleared': highestBossRaidLevelCleared,
      'claimedBossRaidBattleIds': claimedBossRaidBattleIds,
      'battleRankProgress': battleRankProgress.toJson(),
    };
  }

  factory Player.fromJson(Map<String, dynamic> json) {
    final rawRegionWins = json['regionWins'];

    return Player(
      playerName: json['playerName'] ?? 'Summoner',
      gold: json['gold'] ?? 1000,
      essence: json['essence'] ?? 0,
      totalSummons: json['totalSummons'] ?? 0,
      epicPity: json['epicPity'] ?? 0,
      legendaryPity: json['legendaryPity'] ?? 0,
      luckLevel: json['luckLevel'] ?? 0,
      creatureCollection: Map<String, int>.from(
        json['creatureCollection'] ?? {},
      ),
      savedLineup: List<String>.from(json['savedLineup'] ?? []),
      lastActive: DateTime.parse(json['lastActive']),
      creatureLevels: _parseIntMap(json['creatureLevels']),
      creatureExp: _parseIntMap(json['creatureExp']),
      regionWins: rawRegionWins is Map
          ? rawRegionWins.map(
              (key, value) => MapEntry(key.toString(), (value as num).toInt()),
            )
          : const {},
      unlockedRegions: List<String>.from(
        json['unlockedRegions'] ?? ['forest_outskirts'],
      ),
      clearedBosses: List<String>.from(json['clearedBosses'] ?? []),
      eventTickets: (json['eventTickets'] as num?)?.toInt() ?? 0,
      eventTokens: _parseIntMap(json['eventTokens']),
      eventSummons: _parseIntMap(json['eventSummons']),
      nexusTokens: (json['nexusTokens'] as num?)?.toInt() ?? 0,
      abyssalCore: (json['abyssalCore'] as num?)?.toInt() ?? 0,
      highestBossRaidLevelCleared:
          (json['highestBossRaidLevelCleared'] as num?)?.toInt() ?? 0,

      claimedBossRaidBattleIds: List<String>.from(
        json['claimedBossRaidBattleIds'] ?? [],
      ),
      battleRankProgress: json['battleRankProgress'] != null
          ? BattleRankProgress.fromJson(
              json['battleRankProgress'] as Map<String, dynamic>,
            )
          : const BattleRankProgress(),
    );
  }

  static Map<String, int> _parseIntMap(dynamic value) {
    if (value is! Map) return const {};

    return value.map(
      (key, amount) => MapEntry(key.toString(), (amount as num).toInt()),
    );
  }
}
