
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/player_model.dart';
import 'screens/home_screen.dart';
import 'services/game_state_service.dart';
import 'services/idle_service.dart';
import 'services/save_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Mengunci orientasi aplikasi ke landscape.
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
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0B18),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          brightness: Brightness.dark,
        ),
      ),
      home: const GameStartupScreen(),
    );
  }
}

class GameStartupScreen extends StatefulWidget {
  const GameStartupScreen({super.key});

  @override
  State<GameStartupScreen> createState() =>
      _GameStartupScreenState();
}

class _GameStartupScreenState extends State<GameStartupScreen> {
  final SaveService _saveService = SaveService();
  final IdleService _idleService = IdleService();

  late Future<GameSession> _gameFuture;

  @override
  void initState() {
    super.initState();
    _gameFuture = _initializeGame();
  }

  Future<GameSession> _initializeGame() async {
    final savedPlayer = await _saveService.loadPlayer();
    final now = DateTime.now();

    final player = savedPlayer ?? Player(lastActive: now);

    final updatedPlayer = _idleService.claimOfflineGold(
      player: player,
      currentTime: now,
    );

    await _saveService.savePlayer(updatedPlayer);

    final gameState = GameStateService(
      initialPlayer: updatedPlayer,
      saveService: _saveService,
    );

    return GameSession(
      gameState: gameState,
      offlineGoldEarned: updatedPlayer.gold - player.gold,
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<GameSession>(
      future: _gameFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF8B5CF6),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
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
                    const Text(
                      'Failed to load game data.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _gameFuture = _initializeGame();
                        });
                      },
                      child: const Text('TRY AGAIN'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final session = snapshot.data!;

        return HomeScreen(
          gameState: session.gameState,
          offlineGoldEarned: session.offlineGoldEarned,
        );
      },
    );
  }
}

class GameSession {
  final GameStateService gameState;
  final int offlineGoldEarned;

  const GameSession({
    required this.gameState,
    required this.offlineGoldEarned,
  });
}
