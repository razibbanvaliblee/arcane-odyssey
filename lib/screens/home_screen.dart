
import 'package:flutter/material.dart';

import '../models/battle_creature.dart';
import '../services/game_state_service.dart';
import 'battle_screen.dart';
import 'collection_screen.dart';
import 'inventory_screen.dart';
import 'profile_screen.dart';
import 'shop_screen.dart';
import 'summon_screen.dart';
import 'team_selection_screen.dart';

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

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BattleScreen(
          playerTeam: team,
          gameState: widget.gameState,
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

                // Hanya menu terpilih yang menampilkan label.
                // Menghemat ruang vertikal pada layar HP.
                labelType: NavigationRailLabelType.selected,

                indicatorColor:
                    const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                selectedIconTheme: const IconThemeData(
                  color: Color(0xFFB794F6),
                ),
                unselectedIconTheme: const IconThemeData(
                  color: Colors.white70,
                ),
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
                    InventoryScreen(
                      gameState: widget.gameState,
                    ),
                    CollectionScreen(
                      gameState: widget.gameState,
                    ),
                    ProfileScreen(
                      gameState: widget.gameState,
                      username: widget.username,
                      onLogout: widget.onLogout,
                    ),
                    ShopScreen(
                      gameState: widget.gameState,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHomeContent(dynamic player) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${player.playerName}!',
                          style: const TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Your magical journey begins here.',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildCurrencyCard(player),
                        if (widget.offlineGoldEarned > 0) ...[
                          const SizedBox(height: 16),
                          _buildOfflineReward(),
                        ],
                        const SizedBox(height: 28),
                        const Text(
                          'YOUR ADVENTURE AWAITS',
                          style: TextStyle(
                            color: Color(0xFFFFD166),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Explore Aetherion, collect powerful '
                          'creatures and build your ultimate team.',
                          style: TextStyle(
                            color: Colors.white70,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 36, 24, 24),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(
                            minHeight: 180,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF452477),
                                Color(0xFF211735),
                                Color(0xFF171329),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(
                              color: const Color(0xFF8B5CF6)
                                  .withValues(alpha: 0.45),
                            ),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                size: 65,
                                color: Color(0xFFFFD166),
                              ),
                              SizedBox(height: 14),
                              Text(
                                'SUMMON YOUR DESTINY',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Discover magical creatures\n'
                                'from across Aetherion.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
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
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _openTeamSelection,
                              icon: const Icon(Icons.shield),
                              label: const Text('BATTLE'),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFB45309),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                ),
                              ),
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

  Widget _buildCurrencyCard(dynamic player) {
    return Card(
      color: const Color(0xFF211B38),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 22,
        ),
        child: Column(
          children: [
            _CurrencyInfo(
              icon: Icons.monetization_on,
              name: 'Gold',
              amount: player.gold.toString(),
            ),
            const Divider(
              height: 28,
              color: Colors.white12,
            ),
            _CurrencyInfo(
              icon: Icons.auto_awesome,
              name: 'Essence',
              amount: player.essence.toString(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineReward() {
    return Card(
      color: const Color(0xFF263D32),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(
              Icons.card_giftcard,
              color: Color(0xFFFFD166),
              size: 28,
            ),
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
          size: 30,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 13,
                ),
              ),
              Text(
                amount,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
