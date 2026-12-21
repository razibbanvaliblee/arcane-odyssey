
import 'package:flutter/material.dart';

import '../data/item_data.dart';
import '../data/limited_creature_data.dart';
import '../data/limited_event_data.dart';
import '../services/game_state_service.dart';
import '../services/audio_service.dart';

class ProfileScreen extends StatelessWidget {
  final GameStateService gameState;
  final String username;
  final Future<void> Function() onLogout;
  final AudioService audioService;

  const ProfileScreen({
    super.key,
    required this.gameState,
    required this.username,
    required this.onLogout,
    required this.audioService,
  });

  static const Color _background = Color(0xFF171329);
  static const Color _cardColor = Color(0xFF211B38);
  static const Color _purple = Color(0xFF8B5CF6);
  static const Color _gold = Color(0xFFFFD166);
  static const Color _green = Color(0xFF66BB6A);
  static const Color _blue = Color(0xFF42A5F5);
  static const Color _orange = Color(0xFFFFA726);

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$day/$month/$year • $hour:$minute';
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _cardColor,
          title: const Text(
            'Logout',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun ini?\n\n'
            'Progress permainan akan disimpan.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('CANCEL'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text('LOGOUT'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await onLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: gameState,
      builder: (context, child) {
        final player = gameState.player;

        final allCreatures = [
          ...ItemData.creatures,
          ...LimitedCreatureData.creatures.map((item) => item.creature),
          ...LimitedEventData.ancientGodsCreatures,
        ];

        final ownedCreatures = allCreatures
            .where(
              (creature) =>
                  (player.creatureCollection[creature.id] ?? 0) > 0,
            )
            .length;

        final totalOwned = player.creatureCollection.values.fold<int>(
          0,
          (total, count) => total + count,
        );

        final totalAvailable = allCreatures.length;

        final collectionProgress = totalAvailable == 0
            ? 0.0
            : (ownedCreatures / totalAvailable).clamp(0.0, 1.0);

        final totalRegionWins = player.regionWins.values.fold<int>(
          0,
          (total, wins) => total + wins,
        );

        final totalEventSummons = player.eventSummons.values.fold<int>(
          0,
          (total, summons) => total + summons,
        );

        return Scaffold(
          backgroundColor: _background,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // LEFT PANEL: SUMMONER IDENTITY
                  Expanded(
                    flex: 3,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildIdentityCard(player.playerName),
                          const SizedBox(height: 12),
                          _buildAccountCard(),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildResourceCard(
                                  icon: Icons.monetization_on,
                                  label: 'GOLD',
                                  value: player.gold,
                                  color: _gold,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildResourceCard(
                                  icon: Icons.auto_awesome,
                                  label: 'ESSENCE',
                                  value: player.essence,
                                  color: _purple,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildLastActiveCard(player.lastActive),
                          const SizedBox(height: 12),
                          _buildLogoutButton(context),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 18),

                  // RIGHT PANEL: SCROLLABLE STATISTICS
                  Expanded(
                    flex: 7,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(
                            'SUMMONER DASHBOARD',
                            'Your journey through the world of Aetherion',
                            Icons.dashboard,
                          ),
                          const SizedBox(height: 16),

                          _buildSectionTitle('ADVENTURE STATISTICS'),
                          const SizedBox(height: 10),

                          GridView.count(
                            crossAxisCount: 3,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 2.1,
                            children: [
                              _buildStatCard(
                                icon: Icons.auto_awesome,
                                label: 'Total Summons',
                                value: player.totalSummons,
                                color: _purple,
                              ),
                              _buildStatCard(
                                icon: Icons.pets,
                                label: 'Total Creatures',
                                value: totalOwned,
                                color: _gold,
                              ),
                              _buildStatCard(
                                icon: Icons.collections,
                                label: 'Unique Creatures',
                                value: ownedCreatures,
                                color: _green,
                              ),
                              _buildStatCard(
                                icon: Icons.flag,
                                label: 'Region Wins',
                                value: totalRegionWins,
                                color: _blue,
                              ),
                              _buildStatCard(
                                icon: Icons.lock_open,
                                label: 'Regions Unlocked',
                                value: player.unlockedRegions.length,
                                color: _green,
                              ),
                              _buildStatCard(
                                icon: Icons.workspace_premium,
                                label: 'Bosses Defeated',
                                value: player.clearedBosses.length,
                                color: _orange,
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          _buildEventSummonCard(totalEventSummons),

                          const SizedBox(height: 20),

                          _buildSectionTitle('CREATURE COLLECTION'),
                          const SizedBox(height: 10),

                          _buildCollectionCard(
                            owned: ownedCreatures,
                            total: totalAvailable,
                            progress: collectionProgress,
                          ),

                          const SizedBox(height: 20),

                          _buildSectionTitle('SUMMON PROGRESS'),
                          const SizedBox(height: 10),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildProgressCard(
                                  icon: Icons.stars,
                                  title: 'Epic Pity',
                                  value: player.epicPity,
                                  maximum: 100,
                                  color: const Color(0xFFAB47BC),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildProgressCard(
                                  icon: Icons.workspace_premium,
                                  title: 'Legendary Pity',
                                  value: player.legendaryPity,
                                  maximum: 500,
                                  color: _orange,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildLuckCard(player.luckLevel),
                              ),
                            ],
                          ),
const SizedBox(height: 20),

_buildSectionTitle('AUDIO SETTINGS'),
const SizedBox(height: 10),

_buildAudioSettings(),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIdentityCard(String playerName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 24,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF58318C),
            Color(0xFF302047),
            Color(0xFF211B38),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: _purple.withValues(alpha: 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: _purple.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _purple.withValues(alpha: 0.25),
              border: Border.all(
                color: _gold,
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _gold.withValues(alpha: 0.15),
                  blurRadius: 18,
                ),
              ],
            ),
            child: const Icon(
              Icons.person,
              size: 52,
              color: _gold,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'SUMMONER',
            style: TextStyle(
              color: _gold,
              fontSize: 11,
              letterSpacing: 3,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            playerName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Adventurer of Aetherion',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white60,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _gold.withValues(alpha: 0.4),
              ),
            ),
            child: const Text(
              '✦  ETERNAL SUMMONER  ✦',
              style: TextStyle(
                color: _gold,
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
Widget _buildAudioSettings() {
  return ListenableBuilder(
    listenable: audioService,
    builder: (context, child) {
      return _panel(
        padding: const EdgeInsets.all(16),
        borderColor: _purple.withValues(alpha: 0.35),
        child: Column(
          children: [
            _buildAudioToggle(
              icon: Icons.music_note,
              title: 'Background Music',
              subtitle: 'Play music during your adventure',
              value: audioService.bgmEnabled,
              onChanged: audioService.setBgmEnabled,
            ),

            const SizedBox(height: 12),

            _buildVolumeSlider(
              title: 'Music Volume',
              value: audioService.bgmVolume,
              enabled: audioService.bgmEnabled,
              onChanged: audioService.setBgmVolume,
            ),

            const Divider(
              color: Colors.white12,
              height: 28,
            ),

            _buildAudioToggle(
              icon: Icons.volume_up,
              title: 'Sound Effects',
              subtitle: 'Play sounds during game actions',
              value: audioService.sfxEnabled,
              onChanged: audioService.setSfxEnabled,
            ),

            const SizedBox(height: 12),

            _buildVolumeSlider(
              title: 'Sound Effects Volume',
              value: audioService.sfxVolume,
              enabled: audioService.sfxEnabled,
              onChanged: audioService.setSfxVolume,
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildAudioToggle({
  required IconData icon,
  required String title,
  required String subtitle,
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  return Row(
    children: [
      Icon(icon, color: _gold, size: 25),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
      Switch(
        value: value,
        activeThumbColor: _gold,
        onChanged: onChanged,
      ),
    ],
  );
}

Widget _buildVolumeSlider({
  required String title,
  required double value,
  required bool enabled,
  required ValueChanged<double> onChanged,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: enabled ? Colors.white70 : Colors.white30,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${(value * 100).round()}%',
            style: TextStyle(
              color: enabled ? _gold : Colors.white30,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      Slider(
        value: value,
        min: 0,
        max: 1,
        divisions: 20,
        activeColor: _purple,
        inactiveColor: Colors.white12,
        onChanged: enabled ? onChanged : null,
      ),
    ],
  );
}
  Widget _buildAccountCard() {
    return _panel(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const Icon(
            Icons.account_circle,
            color: _purple,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ACCOUNT',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '@$username',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResourceCard({
    required IconData icon,
    required String label,
    required int value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastActiveCard(DateTime lastActive) {
    return _panel(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          const Icon(
            Icons.access_time,
            color: _gold,
            size: 24,
          ),
          const SizedBox(height: 8),
          const Text(
            'LAST ACTIVE',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _formatDate(lastActive),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _confirmLogout(context),
        icon: const Icon(Icons.logout, size: 18),
        label: const Text(
          'LOGOUT',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.redAccent,
          side: const BorderSide(color: Colors.redAccent),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return _panel(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 16,
      ),
      borderColor: _purple.withValues(alpha: 0.4),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _purple.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: _gold,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 17,
          decoration: BoxDecoration(
            color: _gold,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: _gold,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required int value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventSummonCard(int totalEventSummons) {
    return _panel(
      padding: const EdgeInsets.all(15),
      borderColor: _orange.withValues(alpha: 0.3),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _orange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.event,
              color: _orange,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LIMITED EVENT SUMMONS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 0.7,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Total summons from limited events',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            totalEventSummons.toString(),
            style: const TextStyle(
              color: _orange,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionCard({
    required int owned,
    required int total,
    required double progress,
  }) {
    return _panel(
      padding: const EdgeInsets.all(17),
      borderColor: _purple.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.menu_book,
                color: _gold,
                size: 22,
              ),
              SizedBox(width: 10),
              Text(
                'AETHERION BESTIARY',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$owned / $total Creatures Discovered',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: _gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 11,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(_purple),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Collect creatures from Normal Summon and Limited Events.',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard({
    required IconData icon,
    required String title,
    required int value,
    required int maximum,
    required Color color,
  }) {
    final progress = (value / maximum).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(height: 9),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '$value / $maximum',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLuckCard(int luckLevel) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _gold.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.casino,
            color: _gold,
            size: 23,
          ),
          const SizedBox(height: 9),
          const Text(
            'Luck Level',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'Lv. $luckLevel',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Luck Upgrade',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(12),
    Color? borderColor,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: child,
    );
  }
}
