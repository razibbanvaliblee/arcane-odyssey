
class Player {
  final String playerName;

  final int gold;
  final int essence;

  final int totalSummons;

  // Sistem pity
  final int epicPity;
  final int legendaryPity;

  // Upgrade keberuntungan
  final int luckLevel;

  // Waktu terakhir pemain aktif
  final DateTime lastActive;

  const Player({
    this.playerName = 'Summoner',
    this.gold = 1000,
    this.essence = 0,
    this.totalSummons = 0,
    this.epicPity = 0,
    this.legendaryPity = 0,
    this.luckLevel = 0,
    required this.lastActive,
  });

  Player copyWith({
    String? playerName,
    int? gold,
    int? essence,
    int? totalSummons,
    int? epicPity,
    int? legendaryPity,
    int? luckLevel,
    DateTime? lastActive,
  }) {
    return Player(
      playerName: playerName ?? this.playerName,
      gold: gold ?? this.gold,
      essence: essence ?? this.essence,
      totalSummons: totalSummons ?? this.totalSummons,
      epicPity: epicPity ?? this.epicPity,
      legendaryPity: legendaryPity ?? this.legendaryPity,
      luckLevel: luckLevel ?? this.luckLevel,
      lastActive: lastActive ?? this.lastActive,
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
      'lastActive': lastActive.toIso8601String(),
    };
  }

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      playerName: json['playerName'] as String? ?? 'Summoner',
      gold: json['gold'] as int? ?? 1000,
      essence: json['essence'] as int? ?? 0,
      totalSummons: json['totalSummons'] as int? ?? 0,
      epicPity: json['epicPity'] as int? ?? 0,
      legendaryPity: json['legendaryPity'] as int? ?? 0,
      luckLevel: json['luckLevel'] as int? ?? 0,
      lastActive: DateTime.parse(
        json['lastActive'] as String,
      ),
    );
  }
}
