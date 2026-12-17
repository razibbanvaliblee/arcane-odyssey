
import 'package:flutter/material.dart';

import '../data/item_data.dart';
import '../models/battle_creature.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';
import '../services/game_state_service.dart';

class TeamSelectionScreen extends StatefulWidget {
  final GameStateService gameState;

  const TeamSelectionScreen({
    super.key,
    required this.gameState,
  });

  @override
  State<TeamSelectionScreen> createState() =>
      _TeamSelectionScreenState();
}

class _TeamSelectionScreenState extends State<TeamSelectionScreen> {
  static const int maxTeamSize = 4;

  final List<String> _selectedIds = [];

  Color _rarityColor(Rarity rarity) {
    switch (rarity) {
      case Rarity.common:
        return const Color(0xFFB0BEC5);
      case Rarity.uncommon:
        return const Color(0xFF66BB6A);
      case Rarity.rare:
        return const Color(0xFF42A5F5);
      case Rarity.epic:
        return const Color(0xFFAB47BC);
      case Rarity.legendary:
        return const Color(0xFFFFA726);
      case Rarity.mythical:
        return const Color(0xFFEF5350);
      case Rarity.divine:
        return const Color(0xFFFFD54F);
      case Rarity.celestial:
        return const Color(0xFF80DEEA);
    }
  }

  List<Creature> _getOwnedCreatures() {
    final collection = widget.gameState.player.creatureCollection;

    final creatures = ItemData.creatures
        .where((creature) => (collection[creature.id] ?? 0) > 0)
        .toList();

    creatures.sort((a, b) {
      final rarityComparison =
          b.rarity.index.compareTo(a.rarity.index);

      if (rarityComparison != 0) {
        return rarityComparison;
      }

      return b.power.compareTo(a.power);
    });

    return creatures;
  }

  void _toggleCreature(Creature creature) {
    setState(() {
      if (_selectedIds.contains(creature.id)) {
        _selectedIds.remove(creature.id);
        return;
      }

      if (_selectedIds.length >= maxTeamSize) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your team is already full!'),
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      _selectedIds.add(creature.id);
    });
  }

  void _confirmTeam(List<Creature> ownedCreatures) {
    if (_selectedIds.length != maxTeamSize) return;

    final selectedCreatures = _selectedIds.map((id) {
      final creature = ownedCreatures.firstWhere(
        (item) => item.id == id,
      );

      return BattleCreature.fromCreature(creature);
    }).toList();

    Navigator.pop<List<BattleCreature>>(
      context,
      selectedCreatures,
    );
  }

  Widget _buildTeamSlot(int index, List<Creature> ownedCreatures) {
    Creature? creature;

    if (index < _selectedIds.length) {
      creature = ownedCreatures.firstWhere(
        (item) => item.id == _selectedIds[index],
      );
    }

    return Expanded(
      child: GestureDetector(
        onTap: creature == null
            ? null
            : () => _toggleCreature(creature!),
        child: Container(
          height: 105,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF211B38),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: creature == null
                  ? Colors.white24
                  : _rarityColor(creature.rarity),
              width: 1.5,
            ),
          ),
          child: creature == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.add_circle_outline,
                      color: Colors.white38,
                      size: 25,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'SLOT ${index + 1}',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(10),
                        ),
                        child: Image.asset(
                          creature.imagePath,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.pets,
                                color: Colors.white38,
                                size: 28,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 5,
                      ),
                      child: Text(
                        creature.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildCreatureCard(Creature creature) {
    final selected = _selectedIds.contains(creature.id);
    final rarityColor = _rarityColor(creature.rarity);

    return GestureDetector(
      onTap: () => _toggleCreature(creature),
      child: Card(
        clipBehavior: Clip.antiAlias,
        color: const Color(0xFF211B38),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? const Color(0xFFFFD166) : rarityColor,
            width: selected ? 2.5 : 1,
          ),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Image.asset(
                    creature.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const ColoredBox(
                        color: Color(0xFF171329),
                        child: Icon(
                          Icons.pets,
                          size: 45,
                          color: Colors.white38,
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(9, 8, 9, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        creature.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        creature.rarity.displayName.toUpperCase(),
                        style: TextStyle(
                          color: rarityColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.bolt,
                            color: Color(0xFFFFD166),
                            size: 15,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              creature.element,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          Text(
                            '${creature.power}',
                            style: const TextStyle(
                              color: Color(0xFFFFD166),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (selected)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD166),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Color(0xFF171329),
                    size: 17,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ownedCreatures = _getOwnedCreatures();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SELECT YOUR TEAM',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF171329),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YOUR BATTLE SQUAD',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${_selectedIds.length}/$maxTeamSize creatures selected',
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(
                      maxTeamSize,
                      (index) => _buildTeamSlot(
                        index,
                        ownedCreatures,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(
              color: Colors.white12,
              height: 25,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'AVAILABLE CREATURES',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Text(
                    '${ownedCreatures.length} owned',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ownedCreatures.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.pets,
                              size: 65,
                              color: Colors.white30,
                            ),
                            SizedBox(height: 15),
                            Text(
                              'No creatures available',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Summon creatures first to build your battle team.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white60),
                            ),
                          ],
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: ownedCreatures.length,
                      itemBuilder: (context, index) {
                        return _buildCreatureCard(
                          ownedCreatures[index],
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: Color(0xFF171329),
                border: Border(
                  top: BorderSide(color: Colors.white12),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _selectedIds.length == maxTeamSize
                      ? () => _confirmTeam(ownedCreatures)
                      : null,
                  icon: const Icon(Icons.shield),
                  label: Text(
                    _selectedIds.length == maxTeamSize
                        ? 'CONFIRM TEAM'
                        : 'SELECT 4 CREATURES',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5CF6),
                    disabledBackgroundColor: Colors.white12,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
