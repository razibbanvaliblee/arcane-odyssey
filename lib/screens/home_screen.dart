
import 'package:flutter/material.dart';

import '../models/battle_creature.dart';
import '../services/game_state_service.dart';
import 'collection_screen.dart';
import 'inventory_screen.dart';
import 'summon_screen.dart';
import 'team_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  final GameStateService gameState;
  final int offlineGoldEarned;

  const HomeScreen({
    super.key,
    required this.gameState,
    required this.offlineGoldEarned,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SummonScreen(
            gameState: widget.gameState,
          ),
        ),
      );
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _openTeamSelection() async {
    final team = await Navigator.push<List<BattleCreature>>(
      context,
      MaterialPageRoute(
        builder: (context) => TeamSelectionScreen(
          gameState: widget.gameState,
        ),
      ),
    );

    if (!mounted || team == null) return;

   ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text(
      '${team.length} creatures ready for battle!',
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
    ),
    backgroundColor: const Color(0xFF263D32),
    behavior: SnackBarBehavior.floating,
    duration: const Duration(seconds: 3),
  ),
);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.gameState,
      builder: (context, child) {
        final player = widget.gameState.player;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              _selectedIndex == 0
                  ? 'ARCANE ODYSSEY'
                  : _selectedIndex == 2
                      ? 'CREATURE INVENTORY'
                      : 'CREATURE COLLECTION',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            centerTitle: true,
            backgroundColor: const Color(0xFF171329),
          ),
          body: IndexedStack(
            index: _selectedIndex == 3
                ? 2
                : _selectedIndex == 2
                    ? 1
                    : 0,
            children: [
              _buildHomeContent(player),
              InventoryScreen(gameState: widget.gameState),
              CollectionScreen(gameState: widget.gameState),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            backgroundColor: const Color(0xFF171329),
            indicatorColor:
                const Color(0xFF8B5CF6).withValues(alpha: 0.25),
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onItemTapped,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.auto_awesome),
                label: 'Summon',
              ),
              NavigationDestination(
                icon: Icon(Icons.pets_outlined),
                selectedIcon: Icon(Icons.pets),
                label: 'Inventory',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Collection',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHomeContent(dynamic player) {
    return SafeArea(
      child: SingleChildScrollView(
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
              if (widget.offlineGoldEarned > 0) ...[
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
                            '${widget.offlineGoldEarned} Gold while offline.',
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
              Container(
                height: 240,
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
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SummonScreen(
                        gameState: widget.gameState,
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
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _openTeamSelection,
                icon: const Icon(Icons.shield),
                label: const Text('BATTLE'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFB45309),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ],
          ),
        ),
      ),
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
