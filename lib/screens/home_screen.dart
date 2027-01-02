import 'dart:async';

import 'package:flutter/material.dart';

import '../data/limited_event_data.dart';
import '../data/item_data.dart';
import '../data/limited_creature_data.dart';
import '../data/eternal_creature_data.dart';
import '../data/nexus_exchange_data.dart';
import '../data/abyssal_exchange_data.dart';
import '../services/game_state_service.dart';
import '../services/audio_service.dart';
import 'collection_screen.dart';
import 'inventory_screen.dart';
import 'limited_event_screen.dart';
import 'profile_screen.dart';
import 'region_selection_screen.dart';
import 'shop_screen.dart';
import 'summon_screen.dart';
import 'boss_raid_screen.dart';
import '../data/boss_raid_data.dart';
import 'battle_rank_screen.dart';

import '../models/battle_creature.dart';
import '../models/battle_rank_active_match.dart';
import '../services/battle_rank_opponent_generator.dart';
import '../services/battle_rank_opponent_preview_service.dart';
import 'battle_rank_opponent_screen.dart';
import 'battle_screen.dart';
import '../data/battle_rank_bot_identity_data.dart';
import '../models/item_model.dart';

class HomeScreen extends StatefulWidget {
  final GameStateService gameState;
  final int offlineGoldEarned;
  final String username;
  final Future<void> Function() onLogout;

  const HomeScreen({
    super.key,
    required this.gameState,
    required this.offlineGoldEarned,
    required this.username,
    required this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  final AudioService _audioService = AudioService();
  final BattleRankOpponentPreviewService _battleRankPreviewService =
      BattleRankOpponentPreviewService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeAudio();
  }

  Future<void> _initializeAudio() async {
    try {
      await _audioService.initialize();

      if (!mounted) {
        await _audioService.dispose();
        return;
      }

      await _audioService.playBgm();
    } catch (e) {
      debugPrint('Audio initialization failed: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _audioService.resumeBgm();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _audioService.pauseBgm();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_audioService.dispose());
    super.dispose();
  }

  // ==========================================
  // NAVIGATION
  // ==========================================

  void _openLimitedEvent() {
    unawaited(_audioService.playUiSfx('audio/sfx/menu_open.mp3'));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LimitedEventScreen(
          gameState: widget.gameState,
          event: LimitedEventData.soloLevelingEvent,
        ),
      ),
    );
  }

  void _openEternalDawnEvent() {
    unawaited(_audioService.playUiSfx('audio/sfx/menu_open.mp3'));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LimitedEventScreen(
          gameState: widget.gameState,
          event: LimitedEventData.eternalDawnEvent,
        ),
      ),
    );
  }

  void _openLeviathansDominionEvent() {
    unawaited(_audioService.playUiSfx('audio/sfx/menu_open.mp3'));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LimitedEventScreen(
          gameState: widget.gameState,
          event: LimitedEventData.leviathansDominionEvent,
        ),
      ),
    );
  }

  void _openeclipseLostSoulsEvent() {
    unawaited(_audioService.playUiSfx('audio/sfx/menu_open.mp3'));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LimitedEventScreen(
          gameState: widget.gameState,
          event: LimitedEventData.eclipseLostSoulsEvent,
        ),
      ),
    );
  }

  void _openRenegadeImmortalEvent() {
    unawaited(_audioService.playUiSfx('audio/sfx/menu_open.mp3'));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LimitedEventScreen(
          gameState: widget.gameState,
          event: LimitedEventData.renegadeImmortalEvent,
        ),
      ),
    );
  }

  void _openBleachEvent() {
    unawaited(_audioService.playUiSfx('audio/sfx/menu_open.mp3'));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LimitedEventScreen(
          gameState: widget.gameState,
          event: LimitedEventData.bleachEvent,
        ),
      ),
    );
  }

  void _openFrierenEvent() {
    unawaited(_audioService.playUiSfx('audio/sfx/menu_open.mp3'));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LimitedEventScreen(
          gameState: widget.gameState,
          event: LimitedEventData.frierenEvent,
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    unawaited(_audioService.playUiSfx('audio/sfx/selection.mp3'));

    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SummonScreen(
            gameState: widget.gameState,
            audioService: _audioService,
          ),
        ),
      );
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  void _openRegionSelection() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RegionSelectionScreen(
          gameState: widget.gameState,
          audioService: _audioService,
        ),
      ),
    );
  }

  void _openBossRaid() {
    unawaited(_audioService.playUiSfx('audio/sfx/menu_open.mp3'));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BossRaidScreen(
          gameState: widget.gameState,
          audioService: _audioService,
        ),
      ),
    );
  }

  Future<void> _findBattleRankOpponent() async {
    var player = widget.gameState.player;
    var progress = player.battleRankProgress;

    if (!progress.isUnlocked) {
      return;
    }

    // Pulihkan pertandingan lama yang tertinggal setelah aplikasi terputus.
    if (progress.hasActiveMatch) {
      final abandonedMatch = progress.activeMatch;

      if (abandonedMatch == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data pertandingan lama tidak valid.')),
        );
        return;
      }

      try {
        final recoveredRecord = await widget.gameState.settleBattleRankMatch(
          matchId: abandonedMatch.matchId,
          isVictory: false,
        );

        if (!mounted) return;

        if (recoveredRecord == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Pertandingan sebelumnya gagal dipulihkan. Coba lagi.',
              ),
            ),
          );
          return;
        }

        // Muat ulang progress setelah settlement berhasil.
        player = widget.gameState.player;
        progress = player.battleRankProgress;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pertandingan sebelumnya dicatat sebagai kekalahan.'),
          ),
        );
      } catch (error) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gagal memulihkan pertandingan sebelumnya. Coba lagi.',
            ),
          ),
        );
        return;
      }
    }

    final lineup = player.savedLineup;

    if (lineup.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih 4 creature terlebih dahulu.')),
      );
      return;
    }

    final generator = BattleRankOpponentGenerator();

    // Gunakan seluruh sumber creature milik pemain,
    // sama seperti TeamSelectionScreen.
    final allCreatures = [
      ...ItemData.creatures,
      ...LimitedCreatureData.creatures.map((limited) => limited.creature),
      ...LimitedEventData.allEventCreatures,
      ...EternalCreatureData.creatures,
      ...NexusExchangeData.rewards.map((reward) => reward.creature),
      ...AbyssalExchangeData.rewards.map((reward) => reward.creature),
    ];

    final ownedCreaturesById = <String, Creature>{};

    for (final creature in allCreatures) {
      if ((player.creatureCollection[creature.id] ?? 0) > 0) {
        ownedCreaturesById.putIfAbsent(creature.id, () => creature);
      }
    }

    final playerCreatures = lineup
        .map((id) => ownedCreaturesById[id])
        .whereType<Creature>()
        .toList();

    if (playerCreatures.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lineup mengandung creature yang tidak ditemukan.'),
        ),
      );
      return;
    }

    // Gunakan level aktual setiap creature dari data progression pemain.
    final playerLevels = <String, int>{
      for (final creature in playerCreatures)
        creature.id: (player.creatureLevels[creature.id] ?? 1).clamp(1, 250),
    };

    final playerTeamPower = generator.calculateTeamPower(
      playerCreatures,
      playerLevels,
    );

    final opponent = _battleRankPreviewService.generate(
      playerTier: progress.tier,
      playerTeamPower: playerTeamPower,
      identities: BattleRankBotIdentityData.identities,
    );

    final previewCreatures = _battleRankPreviewService.toPreviewCreatures(
      opponent,
    );

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BattleRankOpponentScreen(
          botProfile: opponent.profile,
          creatures: previewCreatures,
          onFight: () async {
            final matchId = DateTime.now().microsecondsSinceEpoch.toString();

            final activeMatch = BattleRankActiveMatch(
              matchId: matchId,
              botId: opponent.profile.botId,
              botName: opponent.profile.botName,
              botTier: opponent.profile.tier,
              startedAt: DateTime.now(),
            );

            final started = await widget.gameState.startBattleRankMatch(
              activeMatch: activeMatch,
            );

            if (!started) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Battle Rank match gagal dimulai.'),
                  ),
                );
              }
              return;
            }

            final playerTeam = playerCreatures.map((creature) {
              return BattleCreature.fromCreature(
                creature,
                level: playerLevels[creature.id] ?? 1,
              );
            }).toList();

            if (!mounted) return;

            Navigator.pop(context);

            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BattleScreen(
                  playerTeam: playerTeam,
                  gameState: widget.gameState,
                  audioService: _audioService,
                  isBattleRank: true,
                  battleRankBotProfile: opponent.profile,
                  battleRankEnemyTeam: opponent.battleTeam,
                  battleRankMatchId: matchId,
                ),
              ),
            );
          },
          onCancel: () {
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  void _openBattleRank() {
    unawaited(_audioService.playUiSfx('audio/sfx/menu_open.mp3'));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BattleRankScreen(
          progress: widget.gameState.player.battleRankProgress,
          onFindOpponent: () {
            Navigator.pop(context);
            unawaited(_findBattleRankOpponent());
          },
        ),
      ),
    );
  }

  String _pageTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'ARCANE ODYSSEY';
      case 2:
        return 'INVENTORY';
      case 3:
        return 'COLLECTION';
      case 4:
        return 'SUMMONER PROFILE';
      case 5:
        return 'ARCANE SHOP';
      default:
        return 'ARCANE ODYSSEY';
    }
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.gameState,
      builder: (context, child) {
        final player = widget.gameState.player;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              _pageTitle(),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            centerTitle: true,
            backgroundColor: const Color(0xFF171329),
          ),
          body: Row(
            children: [
              NavigationRail(
                backgroundColor: const Color(0xFF171329),
                selectedIndex: _selectedIndex,
                onDestinationSelected: _onItemTapped,
                labelType: NavigationRailLabelType.selected,
                indicatorColor: const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                selectedIconTheme: const IconThemeData(
                  color: Color(0xFFB794F6),
                ),
                unselectedIconTheme: const IconThemeData(color: Colors.white70),
                selectedLabelTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
                unselectedLabelTextStyle: const TextStyle(
                  color: Colors.white60,
                  fontSize: 11,
                ),
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: Text('Home'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.auto_awesome),
                    label: Text('Summon'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.pets_outlined),
                    selectedIcon: Icon(Icons.pets),
                    label: Text('Inventory'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book),
                    label: Text('Collection'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: Text('Profile'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.storefront_outlined),
                    selectedIcon: Icon(Icons.storefront),
                    label: Text('Shop'),
                  ),
                ],
              ),
              const VerticalDivider(
                width: 1,
                thickness: 1,
                color: Color(0xFF302747),
              ),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex == 5
                      ? 4
                      : _selectedIndex == 4
                      ? 3
                      : _selectedIndex == 3
                      ? 2
                      : _selectedIndex == 2
                      ? 1
                      : 0,
                  children: [
                    _buildHomeContent(player),
                    InventoryScreen(gameState: widget.gameState),
                    CollectionScreen(gameState: widget.gameState),
                    ProfileScreen(
                      gameState: widget.gameState,
                      username: widget.username,
                      onLogout: widget.onLogout,
                      audioService: _audioService,
                    ),
                    ShopScreen(gameState: widget.gameState),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // HOME CONTENT
  // ==========================================

  Widget _buildHomeContent(dynamic player) {
    final now = DateTime.now().toUtc();

    final showSoloLevelingBanner =
        LimitedEventData.soloLevelingEvent.isActive(now) ||
        now.isBefore(LimitedEventData.soloLevelingEvent.startAt);

    final showEternalDawnBanner =
        LimitedEventData.eternalDawnEvent.isActive(now) ||
        now.isBefore(LimitedEventData.eternalDawnEvent.startAt);

    final showLeviathansDominionBanner =
        LimitedEventData.leviathansDominionEvent.isActive(now) ||
        now.isBefore(LimitedEventData.leviathansDominionEvent.startAt);

    final showEclipseOfTheLostSoulsBanner =
        LimitedEventData.eclipseLostSoulsEvent.isActive(now) ||
        now.isBefore(LimitedEventData.eclipseLostSoulsEvent.startAt);
    final showRenegadeImmortalBanner =
        LimitedEventData.renegadeImmortalEvent.isActive(now) ||
        now.isBefore(LimitedEventData.renegadeImmortalEvent.startAt);
    final showBleachBanner =
        LimitedEventData.bleachEvent.isActive(now) ||
        now.isBefore(LimitedEventData.bleachEvent.startAt);
    final showFrierenBanner =
        LimitedEventData.frierenEvent.isActive(now) ||
        now.isBefore(LimitedEventData.frierenEvent.startAt);

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // LEFT PANEL
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 12, 24),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'WELCOME BACK, SUMMONER',
                          style: TextStyle(
                            color: Color(0xFFFFD166),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          player.playerName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 29,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Your legend begins in the world of Aetherion.',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 26),

                        _buildCurrencyCard(player),

                        if (widget.offlineGoldEarned > 0) ...[
                          const SizedBox(height: 14),
                          _buildOfflineReward(),
                        ],

                        const SizedBox(height: 28),

                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 22,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD166),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'YOUR ADVENTURE AWAITS',
                              style: TextStyle(
                                color: Color(0xFFFFD166),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.3,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Explore mysterious realms, discover powerful '
                          'creatures and forge your ultimate team.',
                          style: TextStyle(
                            color: Colors.white70,
                            height: 1.6,
                            fontSize: 13,
                          ),
                        ),

                        // LIMITED EVENT BANNERS
                        if (showSoloLevelingBanner) ...[
                          const SizedBox(height: 20),
                          _buildLimitedEventBanner(),
                        ],

                        if (showEternalDawnBanner) ...[
                          const SizedBox(height: 12),
                          _buildEternalDawnBanner(),
                        ],

                        if (showLeviathansDominionBanner) ...[
                          const SizedBox(height: 12),
                          _buildLeviathansDominionBanner(),
                        ],
                        if (showEclipseOfTheLostSoulsBanner) ...[
                          const SizedBox(height: 12),
                          _buildEclipseOfTheLostSoulsBanner(),
                        ],
                        if (showRenegadeImmortalBanner) ...[
                          const SizedBox(height: 12),
                          _buildRenegadeImmortalBanner(),
                        ],
                        if (showBleachBanner) ...[
                          const SizedBox(height: 12),
                          _buildBleachEventBanner(),
                        ],
                        if (showFrierenBanner) ...[
                          const SizedBox(height: 12),
                          _buildFrierenEventBanner(),
                        ],
                        if (widget.gameState.isBossRaidUnlocked) ...[
                          const SizedBox(height: 16),
                          _buildBossRaidBanner(),
                        ],
                        const SizedBox(height: 16),
                        _buildBattleRankBanner(),
                      ],
                    ),
                  ),
                ),
              ),

              // RIGHT PANEL
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 24, 24, 24),
                  child: Column(
                    children: [
                      Expanded(child: _buildHeroSection()),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              label: 'SUMMON',
                              icon: Icons.auto_awesome,
                              color: const Color(0xFF8B5CF6),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SummonScreen(
                                      gameState: widget.gameState,
                                      audioService: _audioService,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _buildActionButton(
                              label: 'BATTLE',
                              icon: Icons.shield,
                              color: const Color(0xFFB7791F),
                              onPressed: _openRegionSelection,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBossRaidBanner() {
    final cleared = widget.gameState.bossRaidClearedLevelCount;

    return Material(
      color: const Color(0xFF211832),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openBossRaid,
        child: Container(
          height: 145,
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFFB56BFF).withValues(alpha: 0.65),
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -15,
                top: -12,
                bottom: -12,
                width: 165,
                child: Opacity(
                  opacity: 0.48,
                  child: Image.asset(
                    'assets/images/bosses/world_devourer.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'NEW CHALLENGE',
                      style: TextStyle(
                        color: Color(0xFFCE93D8),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'THE WORLD DEVOURER',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Text(
                      'THE EATER OF WORLDS',
                      style: TextStyle(
                        color: Color(0xFFB56BFF),
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$cleared / ${BossRaidData.totalLevels} RAID LEVELS CLEARED',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'ENTER BOSS RAID  →',
                      style: TextStyle(
                        color: Color(0xFFFFD166),
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBattleRankBanner() {
    final progress = widget.gameState.player.battleRankProgress;

    return Material(
      color: const Color(0xFF211832),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openBattleRank,
        child: Container(
          height: 125,
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFFFFD166).withValues(alpha: 0.65),
            ),
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF39205F), Color(0xFF211735), Color(0xFF100D20)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(
                  Icons.military_tech,
                  color: Color(0xFFFFD166),
                  size: 48,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'NEW GAME MODE',
                        style: TextStyle(
                          color: Color(0xFFB388FF),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'BATTLE RANK',
                        style: TextStyle(
                          color: Color(0xFFFFD166),
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        progress.isUnlocked
                            ? 'Compete for the highest rank'
                            : 'Unlock a new competitive challenge',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFFFFD166),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // LIMITED EVENT BANNERS
  // ==========================================

  Widget _buildLimitedEventBanner() {
    final event = LimitedEventData.soloLevelingEvent;
    final now = DateTime.now().toUtc();
    final isActive = event.isActive(now);
    final isUpcoming = now.isBefore(event.startAt);

    final characters = LimitedEventData.soloLevelingCreatures;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openLimitedEvent,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 112,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF8B5CF6).withValues(alpha: 0.75),
            ),
            gradient: const LinearGradient(
              colors: [Color(0xFF301B46), Color(0xFF211329), Color(0xFF100D18)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -5,
                top: 4,
                bottom: 4,
                width: 190,
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    for (int i = 0; i < characters.length; i++)
                      Positioned(
                        right: i * 23.0,
                        top: 8,
                        bottom: 8,
                        child: Image.asset(
                          characters[characters.length - 1 - i].imagePath,
                          width: 65,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 160, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFFB794F6),
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isActive
                              ? 'LIMITED EVENT'
                              : isUpcoming
                              ? 'COMING SOON'
                              : 'EVENT ENDED',
                          style: const TextStyle(
                            color: Color(0xFFB794F6),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'RISE OF THE SHADOW MONARCH',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Solo Leveling Limited Event',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Positioned(
                right: 12,
                bottom: 9,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFFB794F6),
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEternalDawnBanner() {
    final event = LimitedEventData.eternalDawnEvent;
    final now = DateTime.now().toUtc();
    final isActive = event.isActive(now);
    final isUpcoming = now.isBefore(event.startAt);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openEternalDawnEvent,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 112,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF8BCBFF).withValues(alpha: 0.85),
            ),
            gradient: const LinearGradient(
              colors: [Color(0xFF163B5C), Color(0xFF24304D), Color(0xFF171329)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: -8,
                bottom: -8,
                width: 150,
                child: Image.asset(
                  'assets/images/creatures/vaelora.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox.shrink();
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 125, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.air,
                          color: Color(0xFF8BCBFF),
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isActive
                              ? 'ETERNAL EVENT'
                              : isUpcoming
                              ? 'COMING SOON'
                              : 'EVENT ENDED',
                          style: const TextStyle(
                            color: Color(0xFF8BCBFF),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'ETERNAL DAWN',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Vaelora • The Eternal Wind',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(0xFFC5E6FF), fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Positioned(
                right: 12,
                bottom: 9,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFF8BCBFF),
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // LEVIATHAN'S DOMINION LIMITED EVENT BANNER
  // ==========================================

  Widget _buildLeviathansDominionBanner() {
    final event = LimitedEventData.leviathansDominionEvent;
    final now = DateTime.now().toUtc();
    final isActive = event.isActive(now);
    final isUpcoming = now.isBefore(event.startAt);
    final characters = LimitedEventData.leviathansDominionCreatures;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openLeviathansDominionEvent,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 112,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF38BDF8).withValues(alpha: 0.8),
            ),
            gradient: const LinearGradient(
              colors: [Color(0xFF123E57), Color(0xFF102D3D), Color(0xFF101A25)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -5,
                top: 4,
                bottom: 4,
                width: 190,
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    for (int i = 0; i < characters.length; i++)
                      Positioned(
                        right: i * 23.0,
                        top: 8,
                        bottom: 8,
                        child: Image.asset(
                          characters[characters.length - 1 - i].imagePath,
                          width: 65,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 160, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.waves,
                          color: Color(0xFF38BDF8),
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isActive
                              ? 'LIMITED EVENT'
                              : isUpcoming
                              ? 'COMING SOON'
                              : 'EVENT ENDED',
                          style: const TextStyle(
                            color: Color(0xFF38BDF8),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'LEVIATHAN\'S DOMINION',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Ancient Terrors of the Deep',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(0xFF9BE7FF), fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Positioned(
                right: 12,
                bottom: 9,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFF38BDF8),
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEclipseOfTheLostSoulsBanner() {
    final event = LimitedEventData.eclipseLostSoulsEvent;
    final now = DateTime.now().toUtc();
    final isActive = event.isActive(now);
    final isUpcoming = now.isBefore(event.startAt);
    final characters = LimitedEventData.eclipseLostSoulsCreatures;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openeclipseLostSoulsEvent,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 112,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF9D7BCE).withValues(alpha: 0.8),
            ),
            gradient: const LinearGradient(
              colors: [Color(0xFF38264F), Color(0xFF21172F), Color(0xFF100D18)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -5,
                top: 4,
                bottom: 4,
                width: 190,
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    for (int i = 0; i < characters.length; i++)
                      Positioned(
                        right: i * 30.0,
                        top: 8,
                        bottom: 8,
                        child: Image.asset(
                          characters[characters.length - 1 - i].imagePath,
                          width: 75,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 160, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.nightlight_round,
                          color: Color(0xFFC4A7E7),
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isActive
                              ? 'LIMITED EVENT'
                              : isUpcoming
                              ? 'COMING SOON'
                              : 'EVENT ENDED',
                          style: const TextStyle(
                            color: Color(0xFFC4A7E7),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'ECLIPSE OF THE LOST SOULS',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Three Celestial Souls • Limited Event',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(0xFFD8C4F5), fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Positioned(
                right: 12,
                bottom: 9,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFFC4A7E7),
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  // ==========================================
  // RENEGADE IMMORTAL LIMITED EVENT BANNER
  // ==========================================

  Widget _buildRenegadeImmortalBanner() {
    final event = LimitedEventData.renegadeImmortalEvent;
    final now = DateTime.now().toUtc();
    final isActive = event.isActive(now);
    final isUpcoming = now.isBefore(event.startAt);

    final characters = LimitedEventData.renegadeImmortalCreatures;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openRenegadeImmortalEvent,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 112,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFD6AD58).withValues(alpha: 0.8),
            ),
            gradient: const LinearGradient(
              colors: [Color(0xFF49351F), Color(0xFF30221C), Color(0xFF100D18)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -5,
                top: 4,
                bottom: 4,
                width: 190,
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    for (int i = 0; i < characters.length; i++)
                      Positioned(
                        right: i * 23.0,
                        top: 8,
                        bottom: 8,
                        child: Image.asset(
                          characters[characters.length - 1 - i].imagePath,
                          width: 65,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 160, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFFFFD166),
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isActive
                              ? 'LIMITED EVENT'
                              : isUpcoming
                              ? 'COMING SOON'
                              : 'EVENT ENDED',
                          style: const TextStyle(
                            color: Color(0xFFFFD166),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'RENEGADE IMMORTAL',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'PATH BEYOND HEAVEN',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(0xFFFFD166), fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Positioned(
                right: 12,
                bottom: 9,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFFFFD166),
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBleachEventBanner() {
    final event = LimitedEventData.bleachEvent;
    final now = DateTime.now().toUtc();
    final isActive = event.isActive(now);
    final isUpcoming = now.isBefore(event.startAt);

    final characters = LimitedEventData.bleachCreatures;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openBleachEvent,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 112,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFE65C5C).withValues(alpha: 0.8),
            ),
            gradient: const LinearGradient(
              colors: [Color(0xFF542323), Color(0xFF30202A), Color(0xFF100D18)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -5,
                top: 4,
                bottom: 4,
                width: 190,
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    for (int i = 0; i < characters.length; i++)
                      Positioned(
                        right: i * 23.0,
                        top: 8,
                        bottom: 8,
                        child: Image.asset(
                          characters[characters.length - 1 - i].imagePath,
                          width: 65,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 160, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFFFF7777),
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isActive
                              ? 'LIMITED EVENT'
                              : isUpcoming
                              ? 'COMING SOON'
                              : 'EVENT ENDED',
                          style: const TextStyle(
                            color: Color(0xFFFF7777),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'BLEACH',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'SOUL REAPER EMBLEM',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFFFFB4B4),
                        fontSize: 10,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Positioned(
                right: 12,
                bottom: 9,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFFFF7777),
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  // ==========================================
  // FRIEREN COLLABORATION EVENT BANNER
  // ==========================================

  Widget _buildFrierenEventBanner() {
    final event = LimitedEventData.frierenEvent;
    final now = DateTime.now().toUtc();
    final isActive = event.isActive(now);
    final isUpcoming = now.isBefore(event.startAt);

    final characters = LimitedEventData.frierenCreatures;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openFrierenEvent,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 112,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF8BCBFF).withValues(alpha: 0.85),
            ),
            gradient: const LinearGradient(
              colors: [Color(0xFF254B68), Color(0xFF26334D), Color(0xFF171329)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -5,
                top: 4,
                bottom: 4,
                width: 190,
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    for (int i = 0; i < characters.length; i++)
                      Positioned(
                        right: i * 23.0,
                        top: 8,
                        bottom: 8,
                        child: Image.asset(
                          characters[characters.length - 1 - i].imagePath,
                          width: 65,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 160, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFF8BCBFF),
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isActive
                              ? 'LIMITED EVENT'
                              : isUpcoming
                              ? 'COMING SOON'
                              : 'EVENT ENDED',
                          style: const TextStyle(
                            color: Color(0xFF8BCBFF),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'FRIEREN: BEYOND THE ETERNAL JOURNEY',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Four Legendary Mages • Collaboration Event',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(0xFFC5E6FF), fontSize: 9),
                    ),
                  ],
                ),
              ),
              const Positioned(
                right: 12,
                bottom: 9,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFF8BCBFF),
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  // ==========================================
  // HERO SECTION
  // ==========================================

  Widget _buildHeroSection() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFD6AD58).withValues(alpha: 0.55),
          width: 1.2,
        ),
        gradient: const LinearGradient(
          colors: [Color(0xFF39205F), Color(0xFF211735), Color(0xFF100D20)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
            blurRadius: 25,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 35,
            right: 35,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFB794F6).withValues(alpha: 0.12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                    blurRadius: 70,
                    spreadRadius: 25,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: -10,
            top: 5,
            bottom: 65,
            width: 270,
            child: Image.asset(
              'assets/images/creatures/aetherion.png',
              fit: BoxFit.contain,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(
                    Icons.auto_awesome,
                    color: Color(0xFFFFD166),
                    size: 90,
                  ),
                );
              },
            ),
          ),
          Positioned(
            left: 22,
            right: 22,
            bottom: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6AD58).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFD6AD58).withValues(alpha: 0.6),
                    ),
                  ),
                  child: const Text(
                    'THE WORLD OF MAGIC',
                    style: TextStyle(
                      color: Color(0xFFFFD166),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'AWAKEN YOUR DESTINY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'A legendary journey awaits beyond the stars.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            top: 18,
            left: 20,
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: Color(0xFFFFD166), size: 15),
                SizedBox(width: 7),
                Text(
                  'ARCANE ODYSSEY',
                  style: TextStyle(
                    color: Color(0xFFFFD166),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ACTION BUTTON
  // ==========================================

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 55,
      child: FilledButton.icon(
        onPressed: () {
          unawaited(_audioService.playUiSfx('audio/sfx/button_click.mp3'));
          onPressed();
        },
        icon: Icon(icon, size: 19),
        label: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            fontSize: 12,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 5,
          shadowColor: color.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // CURRENCY CARD
  // ==========================================

  Widget _buildCurrencyCard(dynamic player) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF211B38),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF8B5CF6).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _CurrencyInfo(
              icon: Icons.monetization_on,
              name: 'GOLD',
              amount: player.gold.toString(),
            ),
          ),
          Container(
            width: 1,
            height: 45,
            color: const Color(0xFFD6AD58).withValues(alpha: 0.3),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _CurrencyInfo(
              icon: Icons.auto_awesome,
              name: 'ESSENCE',
              amount: player.essence.toString(),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // OFFLINE REWARD
  // ==========================================

  Widget _buildOfflineReward() {
    return Card(
      color: const Color(0xFF263D32),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.card_giftcard, color: Color(0xFFFFD166), size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Welcome back! You earned '
                '${widget.offlineGoldEarned} Gold while offline.',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// CURRENCY INFO WIDGET
// ==========================================

class _CurrencyInfo extends StatelessWidget {
  final IconData icon;
  final String name;
  final String amount;

  const _CurrencyInfo({
    required this.icon,
    required this.name,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFFFD166), size: 27),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                amount,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
