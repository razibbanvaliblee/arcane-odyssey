import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/player_model.dart';
import 'models/user_model.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';
import 'services/game_state_service.dart';
import 'services/battle_rank_progress_service.dart';
import 'services/idle_service.dart';
import 'services/save_service.dart';
import 'utils/app_theme.dart';
import 'services/region_progress_service.dart';
import 'data/limited_event_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const ArcaneOdysseyApp());
}

class ArcaneOdysseyApp extends StatelessWidget {
  const ArcaneOdysseyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Arcane Odyssey',
      theme: AppTheme.dark,
      home: const GameStartupScreen(),
    );
  }
}

class GameStartupScreen extends StatefulWidget {
  const GameStartupScreen({super.key});

  @override
  State<GameStartupScreen> createState() => _GameStartupScreenState();
}

class _GameStartupScreenState extends State<GameStartupScreen> {
  final AuthService _authService = AuthService();
  final IdleService _idleService = IdleService();

  late Future<UserModel?> _authFuture;

  UserModel? _authenticatedUser;
  Future<GameSession>? _gameFuture;

  @override
  void initState() {
    super.initState();
    _authFuture = _authService.getCurrentUser();
  }

  Future<void> _handleAuthenticated(UserModel user) async {
    setState(() {
      _authenticatedUser = user;
      _gameFuture = _initializeGame(user);
    });
  }

  Future<void> _handleLogout(GameStateService gameState) async {
    await gameState.saveGame();
    gameState.dispose();
    await _authService.logout();

    if (!mounted) return;

    setState(() {
      _authenticatedUser = null;
      _gameFuture = null;
      _authFuture = Future<UserModel?>.value(null);
    });
  }

  Future<GameSession> _initializeGame(UserModel user) async {
    final saveService = SaveService(userId: user.id);

    // Migrasikan save lama jika belum pernah dilakukan.
    await saveService.migrateLegacySave();

    final savedPlayer = await saveService.loadPlayer();

    final migratedPlayer = await saveService.migrateOldEternalDawnTokens(
      savedPlayer,
    );
    final now = DateTime.now();

    final player =
        migratedPlayer ?? Player(playerName: user.playerName, lastActive: now);

    // Sinkronisasi region berdasarkan riwayat Boss yang dikalahkan.
    final synchronizedPlayer = RegionProgressService()
        .synchronizeUnlockedRegions(player: player);

    // Periksa unlock Battle Rank untuk save baru maupun save lama.
    final normalBattleWins = synchronizedPlayer.regionWins.values.fold<int>(
      0,
      (total, wins) => total + wins,
    );

    final battleRankProgress = BattleRankProgressService.unlockIfEligible(
      progress: synchronizedPlayer.battleRankProgress,
      reachedRegion3: synchronizedPlayer.unlockedRegions.contains(
        'frozen_abyss',
      ),
      normalBattleWins: normalBattleWins,
      ownedCreatureCount: synchronizedPlayer.creatureCollection.length,
    );

    final rankReadyPlayer = synchronizedPlayer.copyWith(
      battleRankProgress: battleRankProgress,
    );

    // Hapus Great Rune jika Elden Ring Limited Event sudah berakhir.
    final eldenRingEndAt = LimitedEventData.eldenRingEvent.endAt.toUtc();

    Player eventCleanedPlayer = rankReadyPlayer;

    if (!DateTime.now().toUtc().isBefore(eldenRingEndAt)) {
      final updatedTokens = Map<String, int>.from(rankReadyPlayer.eventTokens)
        ..remove(LimitedEventData.eldenRingId);

      eventCleanedPlayer = rankReadyPlayer.copyWith(eventTokens: updatedTokens);
    }
    // Klaim hadiah offline.
    final updatedPlayer = _idleService.claimOfflineGold(
      player: eventCleanedPlayer,
      currentTime: now,
    );

    // Simpan progres terbaru.
    await saveService.savePlayer(updatedPlayer);

    final gameState = GameStateService(
      initialPlayer: updatedPlayer,
      saveService: saveService,
    );

    return GameSession(
      gameState: gameState,
      offlineGoldEarned: updatedPlayer.gold - player.gold,
    );
  }

  Widget _buildLoadingScreen() {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
    );
  }

  Widget _buildErrorScreen(String message, VoidCallback onRetry) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 50,
              ),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('TRY AGAIN')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGame(UserModel user) {
    _gameFuture ??= _initializeGame(user);

    return FutureBuilder<GameSession>(
      future: _gameFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingScreen();
        }

        if (snapshot.hasError) {
          return _buildErrorScreen('Failed to load game data.', () {
            setState(() {
              _gameFuture = _initializeGame(user);
            });
          });
        }

        final session = snapshot.data!;

        return HomeScreen(
          gameState: session.gameState,
          offlineGoldEarned: session.offlineGoldEarned,
          username: user.username,
          onLogout: () => _handleLogout(session.gameState),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_authenticatedUser != null) {
      return _buildGame(_authenticatedUser!);
    }

    return FutureBuilder<UserModel?>(
      future: _authFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingScreen();
        }

        if (snapshot.hasError) {
          return _buildErrorScreen('Failed to check login session.', () {
            setState(() {
              _authFuture = _authService.getCurrentUser();
            });
          });
        }

        final user = snapshot.data;

        if (user == null) {
          return AuthScreen(onAuthenticated: _handleAuthenticated);
        }

        return _buildGame(user);
      },
    );
  }
}

class GameSession {
  final GameStateService gameState;
  final int offlineGoldEarned;

  const GameSession({required this.gameState, required this.offlineGoldEarned});
}
