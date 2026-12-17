
import 'package:flutter/material.dart';

import '../data/item_data.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';
import '../services/game_state_service.dart';

class InventoryScreen extends StatefulWidget {
  final GameStateService gameState;

  const InventoryScreen({
    super.key,
    required this.gameState,
  });

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  Rarity? _selectedRarity;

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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.gameState,
      builder: (context, child) {
        final player = widget.gameState.player;

        final ownedCreatures = ItemData.creatures
            .where(
              (creature) =>
                  (player.creatureCollection[creature.id] ?? 0) > 0,
            )
            .toList()
          ..sort((a, b) {
            final rarityComparison =
                b.rarity.index.compareTo(a.rarity.index);

            if (rarityComparison != 0) {
              return rarityComparison;
            }

            return b.power.compareTo(a.power);
          });

        final totalOwned = player.creatureCollection.values.fold<int>(
          0,
          (total, count) => total + count,
        );

        final filteredCreatures = _selectedRarity == null
            ? ownedCreatures
            : ownedCreatures
                .where(
                  (creature) => creature.rarity == _selectedRarity,
                )
                .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'INVENTORY',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            centerTitle: true,
            backgroundColor: const Color(0xFF171329),
          ),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _InventoryStatCard(
                          icon: Icons.pets,
                          label: 'Total Creatures',
                          value: totalOwned.toString(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InventoryStatCard(
                          icon: Icons.collections,
                          label: 'Unique Creatures',
                          value: ownedCreatures.length.toString(),
                        ),
                      ),
                    ],
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Text(
                    'FILTER BY RARITY',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      fontSize: 12,
                    ),
                  ),
                ),

                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('All'),
                          selected: _selectedRarity == null,
                          onSelected: (_) {
                            setState(() => _selectedRarity = null);
                          },
                        ),
                      ),
                      ...Rarity.values.map((rarity) {
                        final color = _rarityColor(rarity);

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(rarity.displayName),
                            selected: _selectedRarity == rarity,
                            selectedColor: color.withValues(alpha: 0.25),
                            side: BorderSide(
                              color: _selectedRarity == rarity
                                  ? color
                                  : Colors.white12,
                            ),
                            onSelected: (_) {
                              setState(() {
                                _selectedRarity = rarity;
                              });
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: filteredCreatures.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 65,
                                  color: Colors.white.withValues(alpha: 0.3),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'No creatures found',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  ownedCreatures.isEmpty
                                      ? 'Summon creatures to fill your inventory!'
                                      : 'You do not own any '
                                          '${_selectedRarity!.displayName} creatures yet.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white60,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.70,
                          ),
                          itemCount: filteredCreatures.length,
                          itemBuilder: (context, index) {
                            final creature = filteredCreatures[index];
                            final count =
                                player.creatureCollection[creature.id] ?? 0;

                            return _CreatureInventoryCard(
                              creature: creature,
                              count: count,
                              rarityColor: _rarityColor(creature.rarity),
                              onTap: () {
                                _showCreatureDetails(
                                  context,
                                  creature,
                                  count,
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCreatureDetails(
    BuildContext context,
    Creature creature,
    int count,
  ) {
    final rarityColor = _rarityColor(creature.rarity);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF171329),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white30,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      creature.imagePath,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 220,
                          color: const Color(0xFF211B38),
                          child: const Icon(
                            Icons.pets,
                            size: 70,
                            color: Colors.white38,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Text(
                    creature.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: rarityColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: rarityColor),
                    ),
                    child: Text(
                      creature.rarity.displayName.toUpperCase(),
                      style: TextStyle(
                        color: rarityColor,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  creature.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: _DetailStat(
                        label: 'ELEMENT',
                        value: creature.element,
                        icon: Icons.bolt,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DetailStat(
                        label: 'POWER',
                        value: creature.power.toString(),
                        icon: Icons.flash_on,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DetailStat(
                        label: 'OWNED',
                        value: count.toString(),
                        icon: Icons.pets,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CreatureInventoryCard extends StatelessWidget {
  final Creature creature;
  final int count;
  final Color rarityColor;
  final VoidCallback onTap;

  const _CreatureInventoryCard({
    required this.creature,
    required this.count,
    required this.rarityColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      color: const Color(0xFF211B38),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: rarityColor.withValues(alpha: 0.65),
          width: 1.2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    creature.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const ColoredBox(
                        color: Color(0xFF171329),
                        child: Icon(
                          Icons.pets,
                          size: 55,
                          color: Colors.white38,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'x$count',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    creature.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    creature.rarity.displayName,
                    style: TextStyle(
                      color: rarityColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      const Icon(
                        Icons.bolt,
                        size: 15,
                        color: Color(0xFFFFD166),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          creature.element,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Text(
                        'PWR ${creature.power}',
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
      ),
    );
  }
}

class _InventoryStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InventoryStatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF211B38),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 15,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFFFFD166),
              size: 27,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DetailStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 13,
        horizontal: 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF211B38),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xFFFFD166),
            size: 22,
          ),
          const SizedBox(height: 7),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}
