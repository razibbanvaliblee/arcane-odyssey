import 'package:flutter/material.dart';

import '../data/boss_raid_data.dart';
import '../models/boss_raid_model.dart';
import '../services/game_state_service.dart';
import 'team_selection_screen.dart';
import 'battle_screen.dart';
import '../services/audio_service.dart';

class BossRaidDetailScreen extends StatelessWidget {
  final GameStateService gameState;
  final BossRaidLevel level;
  final AudioService audioService;

  const BossRaidDetailScreen({
    super.key,
    required this.gameState,
    required this.level,
    required this.audioService,
  });

  static const Color backgroundColor = Color(0xFF100D1B);
  static const Color panelColor = Color(0xFF211832);
  static const Color accentColor = Color(0xFFB56BFF);

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return Colors.greenAccent;
      case 'Normal':
        return Colors.lightBlueAccent;
      case 'Hard':
        return Colors.orangeAccent;
      case 'Extreme':
        return Colors.redAccent;
      case 'Nightmare':
        return Colors.purpleAccent;
      case 'Hell':
        return const Color(0xFFFF5722);
      case 'Abyss':
        return const Color(0xFFE53935);
      case 'Catastrophic':
        return const Color(0xFFFF1744);
      case 'Apocalyptic':
        return const Color(0xFFB71C1C);
      case 'Godslayer':
        return const Color(0xFFFFD700);
      default:
        return Colors.white70;
    }
  }

  Future<void> _challengeBoss(BuildContext context) async {
    if (!gameState.isBossRaidLevelUnlocked(level.level)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This Raid Level is locked!')),
      );
      return;
    }

    final selectedTeam = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeamSelectionScreen(gameState: gameState),
      ),
    );

    if (!context.mounted || selectedTeam == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BattleScreen(
          playerTeam: selectedTeam,
          gameState: gameState,
          audioService: audioService,
          isBossRaid: true,
          raidLevel: level.level,
        ),
      ),
    );
  }

  Widget _statCard(String label, int value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: accentColor, size: 18),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 10),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rewardCard(String title, BossRaidReward reward) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: accentColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          _rewardRow(Icons.auto_awesome, '${reward.essence} Essence'),
          _rewardRow(Icons.monetization_on, '${reward.gold} Gold'),
          _rewardRow(Icons.trending_up, '${reward.creatureExp} Creature EXP'),
        ],
      ),
    );
  }

  Widget _rewardRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFFD166), size: 17),
          const SizedBox(width: 9),
          Text(
            value,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _abilityCard({
    required String name,
    required String description,
    required String frequency,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt, color: accentColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                frequency,
                style: const TextStyle(
                  color: accentColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            description,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstReward = level.firstClearReward;
    final repeatReward = level.repeatReward;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        title: Text('RAID LEVEL ${level.level}'),
      ),
      body: ListenableBuilder(
        listenable: gameState,
        builder: (context, child) {
          final isCleared = gameState.isBossRaidLevelCleared(level.level);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    height: 230,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/bosses/world_devourer.png',
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.95),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'LEVEL ${level.level} • ${level.difficulty.toUpperCase()}',
                                style: TextStyle(
                                  color: _difficultyColor(level.difficulty),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'THE WORLD DEVOURER',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const Text(
                                'THE EATER OF WORLDS',
                                style: TextStyle(
                                  color: accentColor,
                                  fontSize: 11,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'BOSS INFORMATION',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.55,
                  children: [
                    _statCard('MAX HP', level.maxHp, Icons.favorite),
                    _statCard('ATTACK', level.attack, Icons.flash_on),
                    _statCard('DEFENSE', level.defense, Icons.shield),
                    _statCard('SPEED', level.speed, Icons.speed),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'ELEMENT',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF542D76),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.dark_mode, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'DARK',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'BOSS ABILITIES',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                _abilityCard(
                  name: BossRaidData.basicAttackName,
                  description: BossRaidData.basicAttackDescription,
                  frequency: 'BASIC ATTACK',
                ),
                _abilityCard(
                  name: BossRaidData.specialAttackName,
                  description: BossRaidData.specialAttackDescription,
                  frequency: 'EVERY 3 TURNS',
                ),
                const SizedBox(height: 12),
                const Text(
                  'REWARDS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                _rewardCard('FIRST CLEAR', firstReward),
                const SizedBox(height: 10),
                _rewardCard('REPEAT CLEAR', repeatReward),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: panelColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isCleared ? Icons.replay : Icons.stars,
                        color: accentColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isCleared
                              ? 'This level has been cleared. You can replay it for repeat rewards.'
                              : 'First clear grants bonus rewards.',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: gameState.isBossRaidLevelUnlocked(level.level)
                        ? () => _challengeBoss(context)
                        : null,
                    icon: const Icon(Icons.shield),
                    label: const Text(
                      'CHALLENGE BOSS',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.white12,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
