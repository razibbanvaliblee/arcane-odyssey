
import 'package:flutter/material.dart';

import '../data/region_data.dart';
import '../models/battle_creature.dart';
import '../models/region_model.dart';
import '../services/game_state_service.dart';
import '../services/region_progress_service.dart';
import 'battle_screen.dart';
import 'team_selection_screen.dart';

class RegionSelectionScreen extends StatefulWidget {
  final GameStateService gameState;

  const RegionSelectionScreen({
    super.key,
    required this.gameState,
  });

  @override
  State<RegionSelectionScreen> createState() =>
      _RegionSelectionScreenState();
}

class _RegionSelectionScreenState
    extends State<RegionSelectionScreen> {
  final RegionProgressService _progressService =
      RegionProgressService();

  // Ikon berbeda untuk setiap Region.
  IconData _getRegionIcon(String regionId) {
    switch (regionId) {
      case 'forest_outskirts':
        return Icons.forest;

      case 'ashen_volcano':
        return Icons.volcano;

      case 'frozen_abyss':
        return Icons.ac_unit;

      case 'abyssal_realm':
        return Icons.dark_mode;

      default:
        return Icons.public;
    }
  }

  Future<List<BattleCreature>?> _selectTeam() async {
    return Navigator.push<List<BattleCreature>>(
      context,
      MaterialPageRoute(
        builder: (context) => TeamSelectionScreen(
          gameState: widget.gameState,
        ),
      ),
    );
  }

  Future<void> _startNormalBattle(Region region) async {
    final team = await _selectTeam();

    if (!mounted || team == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BattleScreen(
          playerTeam: team,
          gameState: widget.gameState,
          regionId: region.id,
        ),
      ),
    );

    if (mounted) setState(() {});
  }

  Future<void> _startBossBattle(Region region) async {
    final isUnlocked = _progressService.isBossUnlocked(
      widget.gameState.player,
      region,
    );

    if (!isUnlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Win 10 normal battles to unlock this Boss!',
          ),
        ),
      );
      return;
    }

    final team = await _selectTeam();

    if (!mounted || team == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BattleScreen(
          playerTeam: team,
          gameState: widget.gameState,
          regionId: region.id,
          isBoss: true,
        ),
      ),
    );

    if (mounted) setState(() {});
  }

  Widget _buildRegionCard(Region region, dynamic player) {
    final isUnlocked =
        _progressService.isRegionUnlocked(player, region.id);

    final wins =
        _progressService.getNormalWins(player, region.id);

    final bossUnlocked =
        _progressService.isBossUnlocked(player, region);

    final bossCleared =
        _progressService.isBossCleared(player, region);

    final progress =
        (wins / region.winsRequiredForBoss).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: isUnlocked
              ? const [
                  Color(0xFF382653),
                  Color(0xFF211735),
                  Color(0xFF171329),
                ]
              : const [
                  Color(0xFF292631),
                  Color(0xFF1B1922),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: isUnlocked
              ? const Color(0xFF8B5CF6).withValues(alpha: 0.65)
              : Colors.white12,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6)
                        .withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isUnlocked
                        ? _getRegionIcon(region.id)
                        : Icons.lock,
                    color: isUnlocked
                        ? const Color(0xFF8BE09B)
                        : Colors.white38,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        region.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${region.difficulty} Difficulty',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isUnlocked ? Icons.lock_open : Icons.lock,
                  color: isUnlocked
                      ? const Color(0xFF8BE09B)
                      : Colors.white38,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              region.description,
              style: const TextStyle(
                color: Colors.white70,
                height: 1.5,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'BOSS PROGRESS',
              style: TextStyle(
                color: Color(0xFFFFD166),
                fontWeight: FontWeight.bold,
                fontSize: 11,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 9),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$wins / ${region.winsRequiredForBoss} Wins',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  bossCleared
                      ? 'BOSS DEFEATED'
                      : bossUnlocked
                          ? 'BOSS UNLOCKED'
                          : 'BOSS LOCKED',
                  style: TextStyle(
                    color: bossCleared
                        ? const Color(0xFF8BE09B)
                        : bossUnlocked
                            ? const Color(0xFFFFD166)
                            : Colors.white54,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation(
                  Color(0xFF8B5CF6),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFFFD166),
                  size: 19,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Boss: ${region.bossName}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Normal Battle
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isUnlocked
                    ? () => _startNormalBattle(region)
                    : null,
                icon: const Icon(Icons.shield),
                label: Text(
                  isUnlocked ? 'NORMAL BATTLE' : 'REGION LOCKED',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5CF6),
                  disabledBackgroundColor: Colors.white12,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),

            // Boss Challenge
            if (bossUnlocked) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _startBossBattle(region),
                  icon: const Icon(
                    Icons.local_fire_department,
                  ),
                  label: Text(
                    bossCleared
                        ? 'CHALLENGE BOSS AGAIN'
                        : 'CHALLENGE BOSS',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFB45309),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],

            if (!bossUnlocked && isUnlocked) ...[
              const SizedBox(height: 9),
              const Text(
                'Win 10 normal battles to challenge this Boss.',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF100D1B),
      appBar: AppBar(
        title: const Text(
          'BATTLE REGIONS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF171329),
      ),
      body: ListenableBuilder(
        listenable: widget.gameState,
        builder: (context, child) {
          final player = widget.gameState.player;
          final regions = RegionData.getAll();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'EXPLORE AETHERION',
                style: TextStyle(
                  color: Color(0xFFFFD166),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose your destination, defeat enemies, '
                'and challenge powerful regional Bosses.',
                style: TextStyle(
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              for (final region in regions)
                _buildRegionCard(region, player),
            ],
          );
        },
      ),
    );
  }
}
