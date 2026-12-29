import 'package:flutter/material.dart';

import '../data/boss_raid_data.dart';
import '../models/boss_raid_model.dart';
import '../services/game_state_service.dart';
import 'boss_raid_detail_screen.dart';
import '../services/audio_service.dart';

class BossRaidScreen extends StatelessWidget {
  final GameStateService gameState;
  final AudioService audioService;

  const BossRaidScreen({
    super.key,
    required this.gameState,
    required this.audioService,
  });

  static const Color backgroundColor = Color(0xFF100D1B);
  static const Color panelColor = Color(0xFF211832);
  static const Color accentColor = Color(0xFFB56BFF);

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return const Color(0xFF66BB6A);
      case 'Normal':
        return const Color(0xFF42A5F5);
      case 'Hard':
        return const Color(0xFFFFA726);
      case 'Extreme':
        return const Color(0xFFEF5350);
      case 'Nightmare':
        return const Color(0xFFCE93D8);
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

  void _openLevel(BuildContext context, BossRaidLevel level) {
    if (!gameState.isBossRaidLevelUnlocked(level.level)) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BossRaidDetailScreen(
          gameState: gameState,
          level: level,
          audioService: audioService,
        ),
      ),
    );
  }

  Widget _buildLevelCard(BuildContext context, BossRaidLevel level) {
    final isUnlocked = gameState.isBossRaidLevelUnlocked(level.level);
    final isCleared = gameState.isBossRaidLevelCleared(level.level);
    final difficultyColor = _difficultyColor(level.difficulty);

    final status = isCleared
        ? 'CLEARED'
        : isUnlocked
        ? 'AVAILABLE'
        : 'LOCKED';

    return Opacity(
      opacity: isUnlocked ? 1 : 0.55,
      child: Material(
        color: panelColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: isUnlocked ? () => _openLevel(context, level) : null,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isCleared
                    ? const Color(0xFF66BB6A)
                    : isUnlocked
                    ? accentColor.withValues(alpha: 0.65)
                    : Colors.white12,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'LEVEL ${level.level}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Icon(
                      isCleared
                          ? Icons.check_circle
                          : isUnlocked
                          ? Icons.lock_open
                          : Icons.lock,
                      color: isCleared
                          ? Colors.greenAccent
                          : isUnlocked
                          ? accentColor
                          : Colors.white38,
                      size: 19,
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  level.difficulty.toUpperCase(),
                  style: TextStyle(
                    color: difficultyColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                _statRow('HP', level.maxHp),
                _statRow('ATK', level.attack),
                _statRow('DEF', level.defense),
                _statRow('SPD', level.speed),
                const Divider(color: Colors.white12, height: 20),
                Text(
                  '${isCleared ? 'REPEAT' : 'FIRST CLEAR'} REWARD',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                _rewardRow(
                  Icons.auto_awesome,
                  '${isCleared ? level.repeatReward.essence : level.firstClearReward.essence} Essence',
                ),
                _rewardRow(
                  Icons.monetization_on,
                  '${isCleared ? level.repeatReward.gold : level.firstClearReward.gold} Gold',
                ),
                const SizedBox(height: 9),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: isCleared
                        ? Colors.green.withValues(alpha: 0.15)
                        : isUnlocked
                        ? accentColor.withValues(alpha: 0.16)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isCleared
                          ? Colors.greenAccent
                          : isUnlocked
                          ? accentColor
                          : Colors.white38,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statRow(String label, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
          Text(
            value.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rewardRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFFD166), size: 13),
          const SizedBox(width: 5),
          Text(
            value,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cleared = gameState.bossRaidClearedLevelCount;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        title: const Text(
          'BOSS RAID',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
      ),
      body: ListenableBuilder(
        listenable: gameState,
        builder: (context, child) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: SizedBox(
                          height: 205,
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
                                      Colors.black.withValues(alpha: 0.9),
                                    ],
                                  ),
                                ),
                              ),
                              const Positioned(
                                left: 16,
                                right: 16,
                                bottom: 14,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'THE WORLD DEVOURER',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'THE EATER OF WORLDS',
                                      style: TextStyle(
                                        color: accentColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'RAID PROGRESS',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          Text(
                            '$cleared / ${BossRaidData.totalLevels} CLEARED',
                            style: const TextStyle(
                              color: accentColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: cleared / BossRaidData.totalLevels,
                          minHeight: 9,
                          backgroundColor: Colors.white12,
                          valueColor: const AlwaysStoppedAnimation(accentColor),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Defeat the World Devourer to earn Essence, Gold '
                        'and Creature EXP. Every cleared level unlocks '
                        'the next challenge.',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'SELECT RAID LEVEL',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final level = BossRaidData.levels[index];
                    return _buildLevelCard(context, level);
                  }, childCount: BossRaidData.totalLevels),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 270,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 330,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
