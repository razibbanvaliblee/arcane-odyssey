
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

  // Battle Regions progression.
  final Map<String, int> regionWins;
  final List<String> unlockedRegions;
  final List<String> clearedBosses;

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
    this.regionWins = const {},
    this.unlockedRegions = const ['forest_outskirts'],
    this.clearedBosses = const [],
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
    Map<String, int>? regionWins,
    List<String>? unlockedRegions,
    List<String>? clearedBosses,
  }) {
    return Player(
      playerName: playerName ?? this.playerName,
      gold: gold ?? this.gold,
      essence: essence ?? this.essence,
      totalSummons: totalSummons ?? this.totalSummons,
      epicPity: epicPity ?? this.epicPity,
      legendaryPity: legendaryPity ?? this.legendaryPity,
      luckLevel: luckLevel ?? this.luckLevel,
      creatureCollection:
          creatureCollection ?? this.creatureCollection,
      savedLineup: savedLineup ?? this.savedLineup,
      lastActive: lastActive ?? this.lastActive,
      regionWins: regionWins ?? this.regionWins,
      unlockedRegions: unlockedRegions ?? this.unlockedRegions,
      clearedBosses: clearedBosses ?? this.clearedBosses,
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
      'regionWins': regionWins,
      'unlockedRegions': unlockedRegions,
      'clearedBosses': clearedBosses,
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
      creatureCollection:
          Map<String, int>.from(json['creatureCollection'] ?? {}),
      savedLineup: List<String>.from(json['savedLineup'] ?? []),
      lastActive: DateTime.parse(json['lastActive']),
      regionWins: rawRegionWins is Map
          ? rawRegionWins.map(
              (key, value) => MapEntry(
                key.toString(),
                (value as num).toInt(),
              ),
            )
          : const {},
      unlockedRegions: List<String>.from(
        json['unlockedRegions'] ?? ['forest_outskirts'],
      ),
      clearedBosses: List<String>.from(
        json['clearedBosses'] ?? [],
      ),
    );
  }
}
