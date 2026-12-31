
class BattleRankMatchRecord {
  final String matchId;
  final String botName;
  final int botTier;
  final String result;

  final int tierBefore;
  final int tierAfter;

  final int starsBefore;
  final int starsAfter;

  final int rankPointsBefore;
  final int rankPointsAfter;

  final int goldEarned;
  final int essenceEarned;

  final DateTime timestamp;

  const BattleRankMatchRecord({
    required this.matchId,
    required this.botName,
    required this.botTier,
    required this.result,
    required this.tierBefore,
    required this.tierAfter,
    required this.starsBefore,
    required this.starsAfter,
    required this.rankPointsBefore,
    required this.rankPointsAfter,
    required this.goldEarned,
    required this.essenceEarned,
    required this.timestamp,
  });

  bool get isVictory => result == 'victory';

  Map<String, dynamic> toJson() {
    return {
      'matchId': matchId,
      'botName': botName,
      'botTier': botTier,
      'result': result,
      'tierBefore': tierBefore,
      'tierAfter': tierAfter,
      'starsBefore': starsBefore,
      'starsAfter': starsAfter,
      'rankPointsBefore': rankPointsBefore,
      'rankPointsAfter': rankPointsAfter,
      'goldEarned': goldEarned,
      'essenceEarned': essenceEarned,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory BattleRankMatchRecord.fromJson(
    Map<String, dynamic> json,
  ) {
    return BattleRankMatchRecord(
      matchId: json['matchId'] as String? ?? '',
      botName: json['botName'] as String? ?? 'Unknown Bot',
      botTier: (json['botTier'] as num?)?.toInt() ?? 0,
      result: json['result'] as String? ?? 'defeat',
      tierBefore: (json['tierBefore'] as num?)?.toInt() ?? 0,
      tierAfter: (json['tierAfter'] as num?)?.toInt() ?? 0,
      starsBefore: (json['starsBefore'] as num?)?.toInt() ?? 0,
      starsAfter: (json['starsAfter'] as num?)?.toInt() ?? 0,
      rankPointsBefore:
          (json['rankPointsBefore'] as num?)?.toInt() ?? 0,
      rankPointsAfter:
          (json['rankPointsAfter'] as num?)?.toInt() ?? 0,
      goldEarned: (json['goldEarned'] as num?)?.toInt() ?? 0,
      essenceEarned: (json['essenceEarned'] as num?)?.toInt() ?? 0,
      timestamp: DateTime.tryParse(
            json['timestamp'] as String? ?? '',
          ) ??
          DateTime.now(),
    );
  }
}
