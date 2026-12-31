import 'package:flutter/material.dart';

import '../models/battle_rank_bot_profile.dart';

class BattleRankPreviewCreature {
  final String name;
  final String imagePath;
  final String rarity;
  final int level;
  final int power;

  const BattleRankPreviewCreature({
    required this.name,
    required this.imagePath,
    required this.rarity,
    required this.level,
    required this.power,
  });
}

class BattleRankOpponentScreen extends StatefulWidget {
  final BattleRankBotProfile botProfile;
  final List<BattleRankPreviewCreature> creatures;
  final Future<void> Function() onFight;
  final VoidCallback onCancel;

  const BattleRankOpponentScreen({
    super.key,
    required this.botProfile,
    required this.creatures,
    required this.onFight,
    required this.onCancel,
  });

  @override
  State<BattleRankOpponentScreen> createState() =>
      _BattleRankOpponentScreenState();
}

class _BattleRankOpponentScreenState extends State<BattleRankOpponentScreen> {
  bool _isStartingBattle = false;

  static const Color backgroundColor = Color(0xFF171329);
  static const Color panelColor = Color(0xFF211B38);
  static const Color goldColor = Color(0xFFFFD166);
  static const Color purpleColor = Color(0xFFB388FF);

  static const List<String> rankNames = [
    'Initiate',
    'Mystic',
    'Arcanist',
    'Dominion',
    'Eclipse',
    'Ascendant',
    'Omniscient',
  ];

  String get botRank {
    final tier = widget.botProfile.tier.clamp(0, 18);

    if (tier == 18) {
      return 'Omniscient';
    }

    final rank = rankNames[tier ~/ 3];
    final division = switch (tier % 3) {
      0 => 'III',
      1 => 'II',
      _ => 'I',
    };

    return '$rank $division';
  }

  Future<void> _fight() async {
    if (_isStartingBattle) return;

    setState(() {
      _isStartingBattle = true;
    });

    try {
      await widget.onFight();
    } finally {
      if (mounted) {
        setState(() {
          _isStartingBattle = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: panelColor,
        foregroundColor: goldColor,
        title: const Text('Opponent Preview'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _isStartingBattle ? null : widget.onCancel,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildBotProfile(),
              const SizedBox(height: 20),
              _buildTeamHeader(),
              const SizedBox(height: 12),
              if (widget.creatures.length != 4)
                const Text(
                  'Opponent team must contain 4 creatures.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.redAccent),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isLandscape = constraints.maxWidth >= 700;

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.creatures.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isLandscape ? 4 : 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: isLandscape ? 0.82 : 0.72,
                      ),
                      itemBuilder: (context, index) {
                        return _buildCreatureCard(widget.creatures[index]);
                      },
                    );
                  },
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isStartingBattle || widget.creatures.length != 4
                    ? null
                    : _fight,
                style: ElevatedButton.styleFrom(
                  backgroundColor: goldColor,
                  foregroundColor: backgroundColor,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: _isStartingBattle
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : const Text(
                        'FIGHT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _isStartingBattle ? null : widget.onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: purpleColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('CANCEL'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBotProfile() {
    final bot = widget.botProfile;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: goldColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: backgroundColor,
            backgroundImage: bot.avatarPath.isNotEmpty
                ? AssetImage(bot.avatarPath)
                : null,
            child: bot.avatarPath.isEmpty
                ? const Icon(Icons.person, color: goldColor, size: 48)
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            bot.botName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: goldColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            botRank,
            style: const TextStyle(
              color: purpleColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Win Rate: ${bot.winRate.toStringAsFixed(1)}%',
            style: const TextStyle(color: Colors.white70),
          ),
          Text(
            'Record: ${bot.wins}W - ${bot.losses}L',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          const Text(
            'TEAM POWER',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          Text(
            bot.teamPower.toString(),
            style: const TextStyle(
              color: goldColor,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamHeader() {
    return const Text(
      'OPPONENT TEAM',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: goldColor,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildCreatureCard(BattleRankPreviewCreature creature) {
    return Container(
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: purpleColor.withValues(alpha: 0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: creature.imagePath.isNotEmpty
                ? Image.asset(
                    creature.imagePath,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (_, __, ___) {
                      return const Center(
                        child: Icon(Icons.pets, color: purpleColor, size: 48),
                      );
                    },
                  )
                : const Center(
                    child: Icon(Icons.pets, color: purpleColor, size: 48),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Text(
                  creature.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  creature.rarity,
                  style: const TextStyle(color: purpleColor, fontSize: 12),
                ),
                Text(
                  'Lv. ${creature.level}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  'Power: ${creature.power}',
                  style: const TextStyle(color: goldColor, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
