
import 'package:flutter/material.dart';

import '../data/item_data.dart';
import '../data/limited_creature_data.dart';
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

  List<Creature> get _allCreatures => [
        ...ItemData.creatures,
        ...LimitedCreatureData.creatures.map(
          (item) => item.creature,
        ),
      ];

  bool _isLimited(String creatureId) {
    return LimitedCreatureData.creatures.any(
      (item) => item.creature.id == creatureId,
    );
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.gameState,
      builder: (context, child) {
        final player = widget.gameState.player;

        final ownedCreatures = _allCreatures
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
          backgroundColor: const Color(0xFF171329),
          body: SafeArea(
            child: Row(
              children: [
                // LEFT PANEL: STATISTICS AND FILTERS
                SizedBox(
                  width: 225,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'COLLECTION STATUS',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 10),

                        _InventoryStatCard(
                          icon: Icons.pets,
                          label: 'Total Creatures',
                          value: totalOwned.toString(),
                        ),
                        const SizedBox(height: 8),
                        _InventoryStatCard(
                          icon: Icons.collections,
                          label: 'Unique Creatures',
                          value: ownedCreatures.length.toString(),
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          'FILTER BY RARITY',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 10),

                        Expanded(
                          child: SingleChildScrollView(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _buildRarityChip(
                                  label: 'All',
                                  selected: _selectedRarity == null,
                                  onTap: () {
                                    setState(() {
                                      _selectedRarity = null;
                                    });
                                  },
                                ),
                                ...Rarity.values.map((rarity) {
                                  return _buildRarityChip(
                                    label: rarity.displayName,
                                    selected: _selectedRarity == rarity,
                                    color: _rarityColor(rarity),
                                    onTap: () {
                                      setState(() {
                                        _selectedRarity = rarity;
                                      });
                                    },
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: Colors.white12,
                ),

                // RIGHT PANEL: CREATURE GRID
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.grid_view_rounded,
                              color: Color(0xFFFFD166),
                              size: 19,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'MY CREATURES',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                letterSpacing: 1,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${filteredCreatures.length} Creatures',
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: filteredCreatures.isEmpty
                            ? _buildEmptyState(ownedCreatures.isEmpty)
                            : GridView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  4,
                                  16,
                                  16,
                                ),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                  childAspectRatio: 0.88,
                                ),
                                itemCount: filteredCreatures.length,
                                itemBuilder: (context, index) {
                                  final creature =
                                      filteredCreatures[index];

                                  final count = player
                                          .creatureCollection[
                                              creature.id] ??
                                      0;

                                  final isLimited =
                                      _isLimited(creature.id);

                                  return _CreatureInventoryCard(
                                    creature: creature,
                                    count: count,
                                    rarityColor:
                                        _rarityColor(creature.rarity),
                                    isLimited: isLimited,
                                    onTap: () {
                                      _showCreatureDetails(
                                        context,
                                        creature,
                                        count,
                                        isLimited,
                                      );
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRarityChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Color? color,
  }) {
    final chipColor = color ?? const Color(0xFFFFD166);

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: selected ? chipColor : Colors.white70,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
      selectedColor: chipColor.withValues(alpha: 0.18),
      backgroundColor: const Color(0xFF211B38),
      side: BorderSide(
        color: selected ? chipColor : Colors.white12,
      ),
      onSelected: (_) => onTap(),
    );
  }

  Widget _buildEmptyState(bool inventoryEmpty) {
    return Center(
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
              inventoryEmpty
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
    );
  }

  void _showCreatureDetails(
    BuildContext context,
    Creature creature,
    int count,
    bool isLimited,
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isLandscape =
                  MediaQuery.of(context).orientation ==
                      Orientation.landscape;

              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight:
                      MediaQuery.of(context).size.height * 0.88,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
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
                      const SizedBox(height: 16),

                      if (isLandscape)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _buildDetailImage(creature, 200, 180),
                            const SizedBox(width: 22),
                            Expanded(
                              child: _buildDetailInformation(
                                creature,
                                count,
                                rarityColor,
                                isLimited,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _buildDetailImage(
                          creature,
                          double.infinity,
                          220,
                        ),
                        const SizedBox(height: 18),
                        _buildDetailInformation(
                          creature,
                          count,
                          rarityColor,
                          isLimited,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDetailImage(
    Creature creature,
    double width,
    double height,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.asset(
        creature.imagePath,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            width: width,
            color: const Color(0xFF211B38),
            child: const Icon(
              Icons.pets,
              size: 70,
              color: Colors.white38,
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailInformation(
    Creature creature,
    int count,
    Color rarityColor,
    bool isLimited,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          creature.name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),

        if (isLimited) ...[
          _buildLimitedBadge(),
          const SizedBox(height: 8),
        ],

        Container(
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
        const SizedBox(height: 14),
        Text(
          creature.description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white70,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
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
      ],
    );
  }

  Widget _buildLimitedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF9C27B0).withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFCE93D8),
        ),
      ),
      child: const Text(
        'LIMITED',
        style: TextStyle(
          color: Color(0xFFE1BEE7),
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _CreatureInventoryCard extends StatelessWidget {
  final Creature creature;
  final int count;
  final Color rarityColor;
  final bool isLimited;
  final VoidCallback onTap;

  const _CreatureInventoryCard({
    required this.creature,
    required this.count,
    required this.rarityColor,
    required this.isLimited,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      color: const Color(0xFF211B38),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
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

                  if (isLimited)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7B1FA2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'LIMITED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),

                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'x$count',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    creature.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    creature.rarity.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: rarityColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.bolt,
                        size: 13,
                        color: Color(0xFFFFD166),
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
                        'PWR ${creature.power}',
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
      margin: EdgeInsets.zero,
      color: const Color(0xFF211B38),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 11,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFFFFD166),
              size: 24,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 9,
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
