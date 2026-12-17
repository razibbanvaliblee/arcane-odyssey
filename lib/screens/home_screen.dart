
import 'package:flutter/material.dart';

import '../services/game_state_service.dart';
import 'summon_screen.dart';

class HomeScreen extends StatelessWidget {
  final GameStateService gameState;
  final int offlineGoldEarned;

  const HomeScreen({
    super.key,
    required this.gameState,
    required this.offlineGoldEarned,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: gameState,
      builder: (context, child) {
        final player = gameState.player;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'ARCANE ODYSSEY',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            centerTitle: true,
            backgroundColor: const Color(0xFF171329),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Welcome, ${player.playerName}!',
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your magical journey begins here.',
                    style: TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 25),

                  Card(
                    color: const Color(0xFF211B38),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _CurrencyInfo(
                            icon: Icons.monetization_on,
                            name: 'Gold',
                            amount: player.gold.toString(),
                          ),
                          _CurrencyInfo(
                            icon: Icons.auto_awesome,
                            name: 'Essence',
                            amount: player.essence.toString(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (offlineGoldEarned > 0) ...[
                    const SizedBox(height: 15),
                    Card(
                      color: const Color(0xFF263D32),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.card_giftcard,
                              color: Color(0xFFFFD166),
                              size: 30,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Welcome back! You earned '
                                '$offlineGoldEarned Gold while offline.',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 30),

                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF35205F),
                            Color(0xFF171329),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 85,
                            color: Color(0xFFFFD166),
                          ),
                          SizedBox(height: 20),
                          Text(
                            'SUMMON YOUR DESTINY',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Discover magical creatures\n'
                            'from across Aetherion.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  FilledButton.icon(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SummonScreen(
          gameState: gameState,
        ),
      ),
    );
  },
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('SUMMON'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6),
                      padding: const EdgeInsets.symmetric(vertical: 18),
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
}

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
        Icon(
          icon,
          color: const Color(0xFFFFD166),
          size: 28,
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(color: Colors.white60),
            ),
            Text(
              amount,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
