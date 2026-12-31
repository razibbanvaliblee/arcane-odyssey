
class BattleRankBotProfile {
  final String botId;
  final String botName;
  final String avatarPath;

  final int tier;
  final double winRate;
  final int wins;
  final int losses;

  final List<String> creatureIds;
  final Map<String, int> creatureLevels;

  final int teamPower;
  final String difficulty;

  const BattleRankBotProfile({
    required this.botId,
    required this.botName,
    required this.avatarPath,
    required this.tier,
    required this.winRate,
    required this.wins,
    required this.losses,
    required this.creatureIds,
    required this.creatureLevels,
    required this.teamPower,
    required this.difficulty,
  });

  int get totalMatches => wins + losses;

  Map<String, dynamic> toJson() {
    return {
      'botId': botId,
      'botName': botName,
      'avatarPath': avatarPath,
      'tier': tier,
      'winRate': winRate,
      'wins': wins,
      'losses': losses,
      'creatureIds': creatureIds,
      'creatureLevels': creatureLevels,
      'teamPower': teamPower,
      'difficulty': difficulty,
    };
  }

  factory BattleRankBotProfile.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawLevels = json['creatureLevels'];

    return BattleRankBotProfile(
      botId: json['botId'] as String? ?? '',
      botName: json['botName'] as String? ?? 'Unknown Bot',
      avatarPath: json['avatarPath'] as String? ?? '',
      tier: (json['tier'] as num?)?.toInt() ?? 0,
      winRate: (json['winRate'] as num?)?.toDouble() ?? 0,
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      losses: (json['losses'] as num?)?.toInt() ?? 0,
      creatureIds: (json['creatureIds'] as List? ?? [])
          .whereType<String>()
          .toList(),
      creatureLevels: rawLevels is Map
          ? rawLevels.map(
              (key, value) => MapEntry(
                key.toString(),
                (value as num).toInt(),
              ),
            )
          : {},
      teamPower: (json['teamPower'] as num?)?.toInt() ?? 0,
      difficulty: json['difficulty'] as String? ?? 'balanced',
    );
  }
}
