
import 'package:flutter/material.dart';

import 'models/player_model.dart';
import 'screens/home_screen.dart';
import 'services/idle_service.dart';
import 'services/save_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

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
  State<GameStartupScreen> createState() => _GameStartupScreenState();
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

    // Membuat pemain baru jika belum memiliki data penyimpanan.
    final player = savedPlayer ??
        Player(lastActive: now);

    // Menghitung hadiah Gold selama pemain offline.
    final updatedPlayer = _idleService.claimOfflineGold(
      player: player,
      currentTime: now,
    );

    // Menyimpan data terbaru.
    await _saveService.savePlayer(updatedPlayer);

    return GameSession(
      player: updatedPlayer,
      offlineGoldEarned: updatedPlayer.gold - player.gold,
    );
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
          player: session.player,
          offlineGoldEarned: session.offlineGoldEarned,
        );
      },
    );
  }
}

class GameSession {
  final Player player;
  final int offlineGoldEarned;

  const GameSession({
    required this.player,
    required this.offlineGoldEarned,
  });
}
