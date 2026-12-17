
import 'package:flutter/material.dart';

import '../data/item_data.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';
import '../services/game_state_service.dart';

class CollectionScreen extends StatefulWidget {
  final GameStateService gameState;

  const CollectionScreen({
    super.key,
    required this.gameState,
  });

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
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

        final discoveredCreatures = ItemData.creatures.where(
          (creature) =>
              (player.creatureCollection[creature.id] ?? 0) > 0,
        ).length;

        final totalCreatures = ItemData.creatures.length;

        final progress = totalCreatures == 0
            ? 0.0
            : discoveredCreatures / totalCreatures;

        final filteredCreatures = ItemData.creatures.where((creature) {
          if (_selectedRarity != null &&
              creature.rarity != _selectedRarity) {
            return false;
          }

          return true;
        }).toList()
          ..sort((a, b) {
            final rarityComparison =
                b.rarity.index.compareTo(a.rarity.index);

            if (rarityComparison != 0) {
              return rarityComparison;
            }

            return b.power.compareTo(a.power);
          });

        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: _buildProgressCard(
                  discovered: discoveredCreatures,
                  total: totalCreatures,
                  progress: progress,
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
                child: GridView.builder(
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

                    final isDiscovered =
                        (player.creatureCollection[creature.id] ?? 0) > 0;

                    return _CollectionCreatureCard(
                      creature: creature,
                      isDiscovered: isDiscovered,
                      rarityColor: _rarityColor(creature.rarity),
                      onTap: isDiscovered
                          ? () => _showCreatureDetails(
                                context,
                                creature,
                              )
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressCard({
    required int discovered,
    required int total,
    required double progress,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF35205F),
            Color(0xFF211B38),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: const Color(0xFF8B5CF6).withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFD166),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'COLLECTION PROGRESS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Color(0xFFFFD166),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$discovered',
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  ' / $total Creatures Discovered',
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFB388FF),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Discover every creature across Aetherion.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _showCreatureDetails(
    BuildContext context,
    Creature creature,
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

class _CollectionCreatureCard extends StatelessWidget {
  final Creature creature;
  final bool isDiscovered;
  final Color rarityColor;
  final VoidCallback? onTap;

  const _CollectionCreatureCard({
    required this.creature,
    required this.isDiscovered,
    required this.rarityColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      color: const Color(0xFF211B38),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDiscovered
              ? rarityColor.withValues(alpha: 0.65)
              : Colors.white12,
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
                  if (isDiscovered)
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
                    )
                  else
                    Container(
                      color: const Color(0xFF171329),
                      child: ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                          Color(0xFF11101A),
                          BlendMode.srcIn,
                        ),
                        child: Image.asset(
                          creature.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.pets,
                              size: 55,
                              color: Colors.white12,
                            );
                          },
                        ),
                      ),
                    ),

                  if (!isDiscovered)
                    Container(
                      color: Colors.black.withValues(alpha: 0.35),
                      child: const Center(
                        child: Icon(
                          Icons.lock,
                          color: Colors.white70,
                          size: 36,
                        ),
                      ),
                    ),

                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isDiscovered ? 'FOUND' : 'UNKNOWN',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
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
                    isDiscovered ? creature.name : 'Unknown Creature',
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
                      color: isDiscovered
                          ? rarityColor
                          : Colors.white38,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Icon(
                        isDiscovered ? Icons.bolt : Icons.lock_outline,
                        size: 15,
                        color: isDiscovered
                            ? const Color(0xFFFFD166)
                            : Colors.white38,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          isDiscovered ? creature.element : '???',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      if (isDiscovered)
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
