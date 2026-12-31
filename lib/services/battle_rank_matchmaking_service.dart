import 'dart:math';

enum BattleRankBotDifficulty { favorable, balanced, challenging }

enum BattleRankTeamComposition { dpsHeavy, healerTeam, supportTeam, balanced }

class BattleRankBotIdentity {
  final String id;
  final String name;
  final String avatarPath;

  const BattleRankBotIdentity({
    required this.id,
    required this.name,
    required this.avatarPath,
  });
}

class BattleRankBotCreature {
  final String id;
  final String rarity;
  final List<String> roles;

  const BattleRankBotCreature({
    required this.id,
    required this.rarity,
    required this.roles,
  });

  bool hasRole(String role) => roles.contains(role);
}

class BattleRankLevelRange {
  final int min;
  final int max;

  const BattleRankLevelRange(this.min, this.max);
}

class BattleRankPowerRange {
  final double min;
  final double max;

  const BattleRankPowerRange(this.min, this.max);
}

/// Hasil matchmaking lengkap agar level dan Power
/// yang dipakai saat preview sama dengan arena.
class BattleRankMatchedTeam {
  final List<BattleRankBotCreature> team;
  final Map<String, int> levels;
  final int teamPower;
  final BattleRankTeamComposition composition;

  const BattleRankMatchedTeam({
    required this.team,
    required this.levels,
    required this.teamPower,
    required this.composition,
  });
}

class BattleRankMatchmakingService {
  BattleRankMatchmakingService({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const int minTier = 0;
  static const int maxTier = 18;

  static const Map<int, BattleRankLevelRange> levelRanges = {
    0: BattleRankLevelRange(1, 40),
    1: BattleRankLevelRange(20, 70),
    2: BattleRankLevelRange(40, 100),
    3: BattleRankLevelRange(60, 130),
    4: BattleRankLevelRange(80, 160),
    5: BattleRankLevelRange(100, 200),
    6: BattleRankLevelRange(150, 250),
  };

  static const Map<int, List<String>> rarityRanges = {
    0: ['Epic', 'Legendary'],
    1: ['Epic', 'Legendary'],
    2: ['Legendary', 'Mythical'],
    3: ['Mythical', 'Divine'],
    4: ['Mythical', 'Divine'],
    5: ['Divine', 'Celestial'],
    6: ['Celestial', 'Eternal'],
  };

  static const Map<int, BattleRankPowerRange> powerRanges = {
    0: BattleRankPowerRange(0.85, 1.00),
    1: BattleRankPowerRange(0.85, 1.00),
    2: BattleRankPowerRange(0.90, 1.05),
    3: BattleRankPowerRange(0.90, 1.05),
    4: BattleRankPowerRange(0.95, 1.10),
    5: BattleRankPowerRange(0.95, 1.10),
    6: BattleRankPowerRange(1.00, 1.15),
  };

  static const Map<BattleRankTeamComposition, List<String>> compositions = {
    BattleRankTeamComposition.dpsHeavy: ['DPS', 'DPS', 'DPS', 'Support'],
    BattleRankTeamComposition.healerTeam: ['DPS', 'DPS', 'Healer', 'Support'],
    BattleRankTeamComposition.supportTeam: [
      'Support',
      'Support',
      'DPS',
      'Healer',
    ],
    BattleRankTeamComposition.balanced: ['DPS', 'DPS', 'Support', 'Support'],
  };

  static const Map<int, List<double>> winRateRanges = {
    0: [35, 50],
    1: [40, 55],
    2: [45, 60],
    3: [50, 65],
    4: [55, 70],
    5: [60, 75],
    6: [65, 85],
  };

  int generateBotTier(int playerTier) {
    final safeTier = playerTier.clamp(minTier, maxTier);
    final playerRank = safeTier == maxTier ? 6 : safeTier ~/ 3;

    final possibleRanks = {
      max(0, playerRank - 1),
      playerRank,
      min(6, playerRank + 1),
    }.toList();

    final selectedRank = possibleRanks[_random.nextInt(possibleRanks.length)];

    if (selectedRank == 6) {
      return maxTier;
    }

    return selectedRank * 3 + _random.nextInt(3);
  }

  BattleRankBotDifficulty generateDifficulty() {
    return BattleRankBotDifficulty.values[_random.nextInt(
      BattleRankBotDifficulty.values.length,
    )];
  }

  BattleRankTeamComposition generateComposition() {
    return BattleRankTeamComposition.values[_random.nextInt(
      BattleRankTeamComposition.values.length,
    )];
  }

  int generateCreatureLevel(int tier) {
    final rank = tier == maxTier ? 6 : tier ~/ 3;
    final range = levelRanges[rank]!;

    return range.min + _random.nextInt(range.max - range.min + 1);
  }

  double generateWinRate(int tier) {
    final rank = tier == maxTier ? 6 : tier ~/ 3;
    final range = winRateRanges[rank]!;

    return range[0] + _random.nextDouble() * (range[1] - range[0]);
  }

  BattleRankBotIdentity generateIdentity(
    List<BattleRankBotIdentity> identities,
  ) {
    if (identities.isEmpty) {
      throw ArgumentError('Bot identity collection cannot be empty.');
    }

    return identities[_random.nextInt(identities.length)];
  }

  List<BattleRankBotCreature> selectTeam({
    required int tier,
    required BattleRankTeamComposition composition,
    required List<BattleRankBotCreature> candidates,
  }) {
    final rank = tier == maxTier ? 6 : tier ~/ 3;
    final allowedRarities = rarityRanges[rank]!;
    final requiredRoles = compositions[composition]!;

    final available = candidates.where((creature) {
      return allowedRarities.contains(creature.rarity);
    }).toList();

    if (available.length < 4) {
      throw StateError('Not enough eligible creatures for Battle Rank bot.');
    }

    final selected = <BattleRankBotCreature>[];
    final remaining = List<BattleRankBotCreature>.from(available);

    for (final role in requiredRoles) {
      final matching = remaining
          .where((creature) => creature.hasRole(role))
          .toList();

      if (matching.isEmpty) {
        throw StateError('Not enough creatures with role $role.');
      }

      final creature = matching[_random.nextInt(matching.length)];

      selected.add(creature);
      remaining.remove(creature);
    }

    return selected;
  }

  Map<String, int> generateCreatureLevels({
    required int tier,
    required List<BattleRankBotCreature> team,
  }) {
    return {
      for (final creature in team) creature.id: generateCreatureLevel(tier),
    };
  }

  int calculateTargetPower({
    required int playerTeamPower,
    required int tier,
    required BattleRankBotDifficulty difficulty,
  }) {
    if (playerTeamPower <= 0) {
      throw ArgumentError.value(
        playerTeamPower,
        'playerTeamPower',
        'Team Power must be greater than zero.',
      );
    }

    final rank = tier == maxTier ? 6 : tier ~/ 3;
    final range = powerRanges[rank]!;

    final multiplier = switch (difficulty) {
      BattleRankBotDifficulty.favorable => range.min,
      BattleRankBotDifficulty.balanced => (range.min + range.max) / 2,
      BattleRankBotDifficulty.challenging => range.max,
    };

    return (playerTeamPower * multiplier).round();
  }

  /// Memilih tim dan mempertahankan level serta Power hasilnya.
  BattleRankMatchedTeam findMatchingTeamResult({
    required int tier,
    required int targetPower,
    required List<BattleRankBotCreature> candidates,
    required int Function(BattleRankBotCreature creature, int level)
    powerCalculator,
    int maxAttempts = 100,
  }) {
    BattleRankMatchedTeam? bestResult;
    var bestDifference = double.infinity;

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final composition = generateComposition();

      try {
        final team = selectTeam(
          tier: tier,
          composition: composition,
          candidates: candidates,
        );

        final levels = generateCreatureLevels(tier: tier, team: team);

        final teamPower = team.fold<int>(0, (total, creature) {
          return total + powerCalculator(creature, levels[creature.id]!);
        });

        final difference = (teamPower - targetPower).abs().toDouble();

        if (difference < bestDifference) {
          bestDifference = difference;

          bestResult = BattleRankMatchedTeam(
            team: team,
            levels: levels,
            teamPower: teamPower,
            composition: composition,
          );
        }

        if (difference <= targetPower * 0.01) {
          return bestResult!;
        }
      } on StateError {
        continue;
      }
    }

    if (bestResult == null) {
      throw StateError('Unable to generate a valid bot team.');
    }

    return bestResult;
  }

  /// Method lama tetap tersedia untuk menjaga kompatibilitas.
  List<BattleRankBotCreature> findMatchingTeam({
    required int tier,
    required int targetPower,
    required List<BattleRankBotCreature> candidates,
    required int Function(BattleRankBotCreature creature, int level)
    powerCalculator,
    int maxAttempts = 100,
  }) {
    return findMatchingTeamResult(
      tier: tier,
      targetPower: targetPower,
      candidates: candidates,
      powerCalculator: powerCalculator,
      maxAttempts: maxAttempts,
    ).team;
  }
}
