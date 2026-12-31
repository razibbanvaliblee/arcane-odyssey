
import 'package:flutter/material.dart';

import '../models/battle_rank_progress.dart';

class BattleRankScreen extends StatelessWidget {
  final BattleRankProgress progress;
  final VoidCallback onFindOpponent;

  const BattleRankScreen({
    super.key,
    required this.progress,
    required this.onFindOpponent,
  });

  static const List<String> rankNames = [
    'Initiate',
    'Mystic',
    'Arcanist',
    'Dominion',
    'Eclipse',
    'Ascendant',
    'Omniscient',
  ];

  String get rankName {
    final tier = progress.tier.clamp(0, 18);

    if (tier == 18) {
      return rankNames[6];
    }

    return rankNames[tier ~/ 3];
  }

  String get divisionName {
    if (progress.tier >= 18) {
      return 'Omniscient';
    }

    switch (progress.tier % 3) {
      case 0:
        return 'Division III';
      case 1:
        return 'Division II';
      default:
        return 'Division I';
    }
  }

  String get protectionStatus {
    if (!progress.earnedProtectionTiers.contains(progress.tier)) {
      return 'Not Earned';
    }

    if (progress.usedProtectionTiers.contains(progress.tier)) {
      return 'Used';
    }

    return 'Available';
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF171329);
    const panelColor = Color(0xFF211B38);
    const goldColor = Color(0xFFFFD166);
    const purpleColor = Color(0xFFB388FF);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: panelColor,
        foregroundColor: goldColor,
        title: const Text(
          'Battle Rank',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: panelColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: goldColor.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.military_tech,
                      color: goldColor,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      rankName,
                      style: const TextStyle(
                        color: goldColor,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      divisionName,
                      style: const TextStyle(
                        color: purpleColor,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (progress.tier < 18) ...[
                      Text(
                        '${progress.stars} / 3 Stars',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: List.generate(
                          3,
                          (index) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Icon(
                                index < progress.stars
                                    ? Icons.star
                                    : Icons.star_border,
                                color: goldColor,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ] else
                      Text(
                        '${progress.rankPoints} RP',
                        style: const TextStyle(
                          color: goldColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildInfoPanel(
                panelColor,
                'Battle Record',
                [
                  'Wins: ${progress.wins}',
                  'Losses: ${progress.losses}',
                  'Win Rate: ${progress.winRate.toStringAsFixed(1)}%',
                  'Best Win Streak: ${progress.bestWinStreak}',
                ],
              ),
              const SizedBox(height: 16),
              _buildInfoPanel(
                panelColor,
                'Rank Protection',
                [
                  protectionStatus,
                ],
              ),
              const SizedBox(height: 24),
              if (!progress.isUnlocked)
                const Text(
                  'Battle Rank is locked. Complete the unlock requirements first.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                )
              else
                ElevatedButton(
                  onPressed: onFindOpponent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: goldColor,
                    foregroundColor: backgroundColor,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  child: const Text(
                    'FIND OPPONENT',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoPanel(
    Color panelColor,
    String title,
    List<String> lines,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFFFD166),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...lines.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                line,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
