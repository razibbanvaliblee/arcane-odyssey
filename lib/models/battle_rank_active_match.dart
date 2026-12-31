
class BattleRankActiveMatch {
  final String matchId;
  final String botId;
  final String botName;
  final int botTier;
  final DateTime startedAt;

  const BattleRankActiveMatch({
    required this.matchId,
    required this.botId,
    required this.botName,
    required this.botTier,
    required this.startedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'matchId': matchId,
      'botId': botId,
      'botName': botName,
      'botTier': botTier,
      'startedAt': startedAt.toIso8601String(),
    };
  }

  factory BattleRankActiveMatch.fromJson(
    Map<String, dynamic> json,
  ) {
    return BattleRankActiveMatch(
      matchId: json['matchId'] as String? ?? '',
      botId: json['botId'] as String? ?? '',
      botName: json['botName'] as String? ?? 'Unknown Bot',
      botTier: (json['botTier'] as num?)?.toInt() ?? 0,
      startedAt: DateTime.tryParse(
            json['startedAt'] as String? ?? '',
          ) ??
          DateTime.now(),
    );
  }
}
