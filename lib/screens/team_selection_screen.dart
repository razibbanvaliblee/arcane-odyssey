import 'package:flutter/material.dart';

import '../data/item_data.dart';
import '../data/limited_creature_data.dart';
import '../data/limited_event_data.dart';
import '../data/nexus_exchange_data.dart';
import '../models/battle_creature.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';
import '../services/game_state_service.dart';
import '../widgets/creature_role_icons.dart';
import '../data/eternal_creature_data.dart';
import '../data/abyssal_exchange_data.dart';

class TeamSelectionScreen extends StatefulWidget {
  final GameStateService gameState;
  final bool isBoss;

  const TeamSelectionScreen({
    super.key,
    required this.gameState,
    this.isBoss = false,
  });

  @override
  State<TeamSelectionScreen> createState() => _TeamSelectionScreenState();
}

class _TeamSelectionScreenState extends State<TeamSelectionScreen> {
  static const int maxTeamSize = 4;

  final List<String> _selectedIds = [];

  @override
  void initState() {
    super.initState();

    final ownedIds = _getOwnedCreatures()
        .map((creature) => creature.id)
        .toSet();

    final selectedIds = <String>{};

    for (final id in widget.gameState.player.savedLineup) {
      if (ownedIds.contains(id) && selectedIds.add(id)) {
        _selectedIds.add(id);
      }

      if (_selectedIds.length == maxTeamSize) {
        break;
      }
    }
  }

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
      case Rarity.eternal:
        return const Color(0xFFFFE8A3);
    }
  }

  List<Creature> _getOwnedCreatures() {
    final collection = widget.gameState.player.creatureCollection;

    // Gabungkan creature reguler, Limited Shop,
    // Limited Event, dan Shattered Nexus Exchange.
    final allCreatures = [
      ...ItemData.creatures,
      ...LimitedCreatureData.creatures.map((limited) => limited.creature),
      ...LimitedEventData.allEventCreatures,
      ...EternalCreatureData.creatures,
      ...NexusExchangeData.rewards.map((reward) => reward.creature),
      ...AbyssalExchangeData.rewards.map((reward) => reward.creature),
    ];

    final creaturesById = <String, Creature>{};

    for (final creature in allCreatures) {
      if ((collection[creature.id] ?? 0) > 0) {
        creaturesById.putIfAbsent(creature.id, () => creature);
      }
    }

    final creatures = creaturesById.values.toList();

    creatures.sort((a, b) {
      final rarityComparison = b.rarity.index.compareTo(a.rarity.index);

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

  Future<void> _confirmTeam(List<Creature> ownedCreatures) async {
    if (_selectedIds.length != maxTeamSize ||
        _selectedIds.toSet().length != maxTeamSize) {
      return;
    }

    final selectedIds = List<String>.from(_selectedIds);

    final selectedCreatures = selectedIds.map((id) {
      final creature = ownedCreatures.firstWhere((item) => item.id == id);

      final level = widget.gameState.player.creatureLevels[creature.id] ?? 1;

      return BattleCreature.fromCreature(creature, level: level);
    }).toList();

    await widget.gameState.saveLineup(selectedIds);

    if (!mounted) return;

    Navigator.pop<List<BattleCreature>>(context, selectedCreatures);
  }

  Widget _buildTeamSlot(int index, List<Creature> ownedCreatures) {
    Creature? creature;

    if (index < _selectedIds.length) {
      creature = ownedCreatures.firstWhere(
        (item) => item.id == _selectedIds[index],
      );
    }

    final rarityColor = creature == null
        ? Colors.white24
        : _rarityColor(creature.rarity);

    final level = creature == null
        ? 1
        : widget.gameState.player.creatureLevels[creature.id] ?? 1;

    return GestureDetector(
      onTap: creature == null ? null : () => _toggleCreature(creature!),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF211B38),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: rarityColor,
            width: creature == null ? 1 : 1.5,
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
            : Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Image.asset(
                        creature.imagePath,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.pets,
                            color: Colors.white38,
                            size: 28,
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    left: 3,
                    right: 3,
                    bottom: 3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            creature.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Lv. $level',
                            style: const TextStyle(
                              color: Color(0xFF80DEEA),
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Positioned(
                    top: 4,
                    right: 4,
                    child: Icon(
                      Icons.check_circle,
                      color: Color(0xFFFFD166),
                      size: 17,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildCreatureCard(Creature creature) {
    final selected = _selectedIds.contains(creature.id);
    final rarityColor = _rarityColor(creature.rarity);
    final level = widget.gameState.player.creatureLevels[creature.id] ?? 1;

    return GestureDetector(
      onTap: () => _toggleCreature(creature),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF211B38),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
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
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const ColoredBox(
                        color: Color(0xFF171329),
                        child: Icon(
                          Icons.pets,
                          size: 40,
                          color: Colors.white38,
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(7, 5, 7, 7),
                  color: const Color(0xFF292344),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        creature.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Lv. $level',
                        style: const TextStyle(
                          color: Color(0xFF80DEEA),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        creature.rarity.displayName.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: rarityColor,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.bolt,
                            color: Color(0xFFFFD166),
                            size: 13,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              creature.element,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 9,
                              ),
                            ),
                          ),
                          Text(
                            '${creature.power}',
                            style: const TextStyle(
                              color: Color(0xFFFFD166),
                              fontSize: 10,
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
            Positioned(
              top: 6,
              left: 6,
              child: CreatureRoleIcons(
                primaryRole: creature.primaryRole,
                secondaryRole: creature.secondaryRole,
              ),
            ),
            if (selected)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD166),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Color(0xFF171329),
                    size: 16,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamPanel(List<Creature> ownedCreatures) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF171329),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF3C2D61), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR BATTLE SQUAD',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${_selectedIds.length}/$maxTeamSize creatures selected',
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.only(bottom: 4),
              physics: const BouncingScrollPhysics(),
              itemCount: maxTeamSize,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, index) {
                return _buildTeamSlot(index, ownedCreatures);
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _selectedIds.length == maxTeamSize
                  ? () => _confirmTeam(ownedCreatures)
                  : null,
              icon: const Icon(Icons.shield, size: 18),
              label: Text(
                _selectedIds.length == maxTeamSize
                    ? 'CONFIRM TEAM'
                    : 'SELECT 4 CREATURES',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF8B5CF6),
                disabledBackgroundColor: Colors.white12,
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white38,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailablePanel(List<Creature> ownedCreatures) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF171329),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF3C2D61), width: 1.2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'AVAILABLE CREATURES',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                '${ownedCreatures.length} owned',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ownedCreatures.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.pets, size: 55, color: Colors.white30),
                        SizedBox(height: 12),
                        Text(
                          'No creatures available',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Summon creatures first to build your battle team.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white60, fontSize: 11),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.only(bottom: 4),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 9,
                          mainAxisSpacing: 9,
                          childAspectRatio: 0.78,
                        ),
                    itemCount: ownedCreatures.length,
                    itemBuilder: (context, index) {
                      return _buildCreatureCard(ownedCreatures[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ownedCreatures = _getOwnedCreatures();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0B18),
      appBar: AppBar(
        title: const Text(
          'SELECT YOUR TEAM',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF171329),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: _buildTeamPanel(ownedCreatures)),
              const SizedBox(width: 12),
              Expanded(flex: 7, child: _buildAvailablePanel(ownedCreatures)),
            ],
          ),
        ),
      ),
    );
  }
}
