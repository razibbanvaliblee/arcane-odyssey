import 'package:flutter/material.dart';

import '../data/item_data.dart';
import '../data/limited_creature_data.dart';
import '../data/limited_event_data.dart';
import '../data/nexus_exchange_data.dart';
import '../data/collaboration_badge_data.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';
import '../services/game_state_service.dart';
import '../services/creature_progression_service.dart';
import '../widgets/creature_role_icons.dart';
import '../data/eternal_creature_data.dart';
import '../widgets/azariel_animated_artwork.dart';
import '../models/battle_creature.dart';
import '../data/creature_skill_data.dart';
import '../models/battle_skill.dart';
import '../data/abyssal_exchange_data.dart';
import '../widgets/eclipse_animated_artwork.dart';
import '../widgets/sylvaria_animated_artwork.dart';
import '../widgets/vaelora_animated_artwork.dart';

class InventoryScreen extends StatefulWidget {
  final GameStateService gameState;

  const InventoryScreen({super.key, required this.gameState});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  Rarity? _selectedRarity;

  static const Color _background = Color(0xFF171329);
  static const Color _panel = Color(0xFF211B38);
  static const Color _gold = Color(0xFFFFD166);
  static const Color _purple = Color(0xFFB388FF);
  static const Color _nexusColor = Color(0xFF80DEEA);

  List<Creature> get _allCreatures {
    final creatures = [
      ...ItemData.creatures,
      ...LimitedCreatureData.creatures.map((item) => item.creature),
      ...LimitedEventData.allEventCreatures,
      ...EternalCreatureData.creatures,
      ...NexusExchangeData.rewards.map((item) => item.creature),
      ...AbyssalExchangeData.rewards.map((item) => item.creature),
    ];

    final uniqueCreatures = <String, Creature>{};

    for (final creature in creatures) {
      uniqueCreatures.putIfAbsent(creature.id, () => creature);
    }

    return uniqueCreatures.values.toList();
  }

  bool _isLimited(String creatureId) {
    return LimitedCreatureData.creatures.any(
          (item) => item.creature.id == creatureId,
        ) ||
        LimitedEventData.allEventCreatures.any(
          (creature) => creature.id == creatureId,
        );
  }

  bool _isNexusExclusive(String creatureId) {
    return NexusExchangeData.rewards.any(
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
      case Rarity.eternal:
        return const Color(0xFFFFE8A3);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.gameState,
      builder: (context, child) {
        final player = widget.gameState.player;

        final ownedCreatures =
            _allCreatures
                .where(
                  (creature) =>
                      (player.creatureCollection[creature.id] ?? 0) > 0,
                )
                .toList()
              ..sort((a, b) {
                final rarityComparison = b.rarity.index.compareTo(
                  a.rarity.index,
                );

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
                  .where((creature) => creature.rarity == _selectedRarity)
                  .toList();

        return Scaffold(
          backgroundColor: _background,
          body: SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: 225,
                  child: _buildSidePanel(
                    totalOwned: totalOwned,
                    uniqueOwned: ownedCreatures.length,
                  ),
                ),
                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: Colors.white12,
                ),
                Expanded(
                  child: _buildCreatureGrid(
                    filteredCreatures,
                    ownedCreatures.length,
                    player.creatureCollection,
                    player.creatureLevels,
                    player.creatureExp,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // SIDE PANEL
  // ============================================================

  Widget _buildSidePanel({required int totalOwned, required int uniqueOwned}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF211936), Color(0xFF19142B)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _gold.withValues(alpha: 0.4)),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: _gold,
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SUMMONER',
                      style: TextStyle(
                        color: _gold,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'INVENTORY',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildSectionLabel('COLLECTION STATUS'),
          const SizedBox(height: 9),
          _InventoryStatCard(
            icon: Icons.pets,
            label: 'Total Creatures',
            value: totalOwned.toString(),
            accentColor: _gold,
          ),
          const SizedBox(height: 8),
          _InventoryStatCard(
            icon: Icons.auto_awesome,
            label: 'Unique Creatures',
            value: uniqueOwned.toString(),
            accentColor: _purple,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.filter_list_rounded, color: _gold, size: 15),
              const SizedBox(width: 6),
              _buildSectionLabel('FILTER BY RARITY'),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Scrollbar(
              thumbVisibility: true,
              thickness: 4,
              radius: const Radius.circular(10),
              child: ListView(
                padding: const EdgeInsets.only(right: 6, bottom: 4),
                physics: const ClampingScrollPhysics(),
                children: [
                  _buildRarityFilter(
                    label: 'All Creatures',
                    selected: _selectedRarity == null,
                    color: _gold,
                    onTap: () {
                      setState(() => _selectedRarity = null);
                    },
                  ),
                  ...Rarity.values.map((rarity) {
                    return _buildRarityFilter(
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
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Colors.white60,
        fontSize: 9,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.1,
      ),
    );
  }

  Widget _buildRarityFilter({
    required String label,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected
            ? color.withValues(alpha: 0.13)
            : _panel.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? color.withValues(alpha: 0.8)
                    : Colors.white.withValues(alpha: 0.06),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.5),
                              blurRadius: 7,
                            ),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: selected ? color : Colors.white70,
                      fontSize: 10,
                      fontWeight: selected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (selected) Icon(Icons.check_circle, color: color, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CREATURE GRID
  // ============================================================

  Widget _buildCreatureGrid(
    List<Creature> creatures,
    int totalUnique,
    Map<String, int> collection,
    Map<String, int> creatureLevels,
    Map<String, int> creatureExp,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 33,
                height: 33,
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.grid_view_rounded,
                  color: _gold,
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MY CREATURES',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Your collected companions',
                      style: TextStyle(color: Colors.white38, fontSize: 9),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _panel,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: _gold.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.pets, color: _gold, size: 13),
                    const SizedBox(width: 6),
                    Text(
                      '${creatures.length} / $totalUnique',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Expanded(
            child: creatures.isEmpty
                ? _buildEmptyState(totalUnique == 0)
                : GridView.builder(
                    padding: const EdgeInsets.only(bottom: 8, right: 2),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 11,
                          mainAxisSpacing: 11,
                          childAspectRatio: 0.88,
                        ),
                    itemCount: creatures.length,
                    itemBuilder: (context, index) {
                      final creature = creatures[index];
                      final count = collection[creature.id] ?? 0;
                      final level = creatureLevels[creature.id] ?? 1;
                      final exp = creatureExp[creature.id] ?? 0;

                      final isLimited = _isLimited(creature.id);
                      final isNexusExclusive = _isNexusExclusive(creature.id);
                      final collaborationBadge =
                          CollaborationBadgeData.getBadge(creature.id);

                      return _CreatureInventoryCard(
                        creature: creature,
                        count: count,
                        rarityColor: _rarityColor(creature.rarity),
                        isLimited: isLimited,
                        isNexusExclusive: isNexusExclusive,
                        collaborationBadge: collaborationBadge,
                        level: level,
                        exp: exp,
                        onTap: () {
                          _showCreatureDetails(
                            context,
                            creature,
                            count,
                            isLimited,
                            isNexusExclusive,
                            collaborationBadge,
                            level,
                            exp,
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool inventoryEmpty) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: _panel.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 75,
              height: 75,
              decoration: BoxDecoration(
                color: _purple.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(color: _purple.withValues(alpha: 0.25)),
              ),
              child: const Icon(Icons.auto_awesome, size: 35, color: _purple),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Creatures Found',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              inventoryEmpty
                  ? 'Your adventure awaits. Summon your first creature and build your collection!'
                  : 'You do not own any '
                        '${_selectedRarity!.displayName} creatures yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CREATURE DETAIL
  // ============================================================

  void _showCreatureDetails(
    BuildContext context,
    Creature creature,
    int count,
    bool isLimited,
    bool isNexusExclusive,
    CollaborationBadge? collaborationBadge,
    int level,
    int exp,
  ) {
    final rarityColor = _rarityColor(creature.rarity);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final isLandscape =
            MediaQuery.of(sheetContext).orientation == Orientation.landscape;

        return Container(
          decoration: const BoxDecoration(
            color: _background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetContext).size.height * 0.88,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (isLandscape)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildDetailImage(creature, 210, 185, rarityColor),
                          const SizedBox(width: 20),
                          Expanded(
                            child: _buildDetailInformation(
                              creature,
                              count,
                              rarityColor,
                              isLimited,
                              isNexusExclusive,
                              collaborationBadge,
                              level,
                              exp,
                            ),
                          ),
                        ],
                      )
                    else ...[
                      _buildDetailImage(
                        creature,
                        double.infinity,
                        225,
                        rarityColor,
                      ),
                      const SizedBox(height: 18),
                      _buildDetailInformation(
                        creature,
                        count,
                        rarityColor,
                        isLimited,
                        isNexusExclusive,
                        collaborationBadge,
                        level,
                        exp,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailImage(
    Creature creature,
    double width,
    double height,
    Color rarityColor,
  ) {
    Widget artwork;

    if (creature.id == 'eternal_001') {
      artwork = AzarielAnimatedArtwork(
        imagePath: creature.imagePath,
        fit: BoxFit.contain,
      );
    } else if (creature.id == 'eternal_002') {
      artwork = SylvariaAnimatedArtwork(
        imagePath: creature.imagePath,
        fit: BoxFit.contain,
      );
    } else if (creature.id == 'eternal_003') {
      artwork = VaeloraAnimatedArtwork(
        imagePath: creature.imagePath,
        fit: BoxFit.contain,
      );
    } else if (creature.id.startsWith('eclipse_lost_souls_')) {
      artwork = EclipseAnimatedArtwork(
        imagePath: creature.imagePath,
        creatureId: creature.id,
        fit: BoxFit.cover,
      );
    } else {
      artwork = Image.asset(
        creature.imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: _panel,
            child: const Icon(Icons.pets, size: 70, color: Colors.white38),
          );
        },
      );
    }
    final artworkScale = creature.id == 'eternal_001' ? 1.35 : 1.25;

    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: rarityColor.withValues(alpha: 0.75),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(color: rarityColor.withValues(alpha: 0.14), blurRadius: 18),
        ],
      ),
      child: creature.id == 'eternal_001' || creature.id == 'eternal_002'
          ? OverflowBox(
              minWidth: width,
              maxWidth: width * artworkScale,
              minHeight: height,
              maxHeight: height * artworkScale,
              alignment: Alignment.center,
              child: SizedBox(
                width: width * artworkScale,
                height: height * artworkScale,
                child: artwork,
              ),
            )
          : ClipRRect(borderRadius: BorderRadius.circular(16), child: artwork),
    );
  }

  Widget _buildDetailInformation(
    Creature creature,
    int count,
    Color rarityColor,
    bool isLimited,
    bool isNexusExclusive,
    CollaborationBadge? collaborationBadge,
    int level,
    int exp,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          creature.name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 23,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 7,
          runSpacing: 7,
          children: [
            _detailBadge(
              creature.rarity.displayName.toUpperCase(),
              rarityColor,
            ),
            if (isNexusExclusive)
              _detailBadge('SHATTERED NEXUS', _nexusColor)
            else ...[
              if (isLimited) _detailBadge('LIMITED', _purple),
              if (collaborationBadge != null)
                _detailBadge(
                  collaborationBadge.label,
                  collaborationBadge.textColor,
                ),
            ],
            CreatureRoleIcons(
              primaryRole: creature.primaryRole,
              secondaryRole: creature.secondaryRole,
            ),
          ],
        ),
        const SizedBox(height: 15),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _panel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFB388FF).withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _DetailStat(
                      label: 'ELEMENT',
                      value: creature.element,
                      icon: Icons.bolt,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DetailStat(
                      label: 'POWER',
                      value: creature.power.toString(),
                      icon: Icons.flash_on,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DetailStat(
                      label: 'OWNED',
                      value: count.toString(),
                      icon: Icons.pets,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (level < CreatureProgressionService.expMaxLevel) ...[
                _buildCreatureStatistics(creature, level),
                const SizedBox(height: 12),
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'BATTLE EXP',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          '$exp / ${CreatureProgressionService.requiredExpForNextLevel(level)}',
                          style: const TextStyle(
                            color: _purple,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value:
                            (exp /
                                    CreatureProgressionService.requiredExpForNextLevel(
                                      level,
                                    ))
                                .clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          _purple,
                        ),
                      ),
                    ),
                  ],
                ),
              ] else
                _buildLevelProgressionPanel(creature, level),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildCreatureSkills(creature),
        const SizedBox(height: 13),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _panel.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Text(
            creature.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(
              child: _DetailStat(
                label: 'ELEMENT',
                value: creature.element,
                icon: Icons.bolt,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _DetailStat(
                label: 'POWER',
                value: creature.power.toString(),
                icon: Icons.flash_on,
              ),
            ),
            const SizedBox(width: 8),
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

  Widget _buildCreatureStatistics(Creature creature, int level) {
    final battleCreature = BattleCreature.fromCreature(creature, level: level);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _purple.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart_rounded, color: _purple, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'CREATURE STATISTICS',
                  style: TextStyle(
                    color: _purple,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Text(
                'LV. $level',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildCreatureStatRow(
            icon: Icons.favorite_rounded,
            label: 'HP',
            value: battleCreature.maxHp,
            color: const Color(0xFFFF6B81),
          ),
          const SizedBox(height: 10),
          _buildCreatureStatRow(
            icon: Icons.gps_fixed_rounded,
            label: 'ATTACK',
            value: battleCreature.attack,
            color: const Color(0xFFFFA726),
          ),
          const SizedBox(height: 10),
          _buildCreatureStatRow(
            icon: Icons.shield_rounded,
            label: 'DEFENSE',
            value: battleCreature.defense,
            color: const Color(0xFF42A5F5),
          ),
          const SizedBox(height: 10),
          _buildCreatureStatRow(
            icon: Icons.flash_on_rounded,
            label: 'SPD',
            value: battleCreature.speed,
            color: const Color(0xFFFFD166),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelProgressionPanel(Creature creature, int initialLevel) {
    var currentLevel = initialLevel;

    return StatefulBuilder(
      builder: (context, setPanelState) {
        final level = currentLevel;
        final isMaxLevel = level >= CreatureProgressionService.maxLevel;

        final goldCost = widget.gameState.getCreatureLevelUpGoldCost(level);
        final essenceCost = widget.gameState.getCreatureLevelUpEssenceCost(
          level,
        );

        final player = widget.gameState.player;

        final canUpgrade =
            !isMaxLevel &&
            player.gold >= goldCost &&
            player.essence >= essenceCost;

        final currentStats = BattleCreature.fromCreature(
          creature,
          level: level,
        );

        final nextStats = isMaxLevel
            ? currentStats
            : BattleCreature.fromCreature(creature, level: level + 1);

        Widget previewStat({
          required String label,
          required int current,
          required int next,
          required Color color,
          required IconData icon,
        }) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 15),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  current.toString(),
                  style: const TextStyle(color: Colors.white54, fontSize: 10),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.arrow_forward,
                    color: Colors.white38,
                    size: 12,
                  ),
                ),
                Text(
                  next.toString(),
                  style: TextStyle(
                    color: isMaxLevel ? color : const Color(0xFF66BB6A),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCreatureStatistics(creature, level),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _panel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isMaxLevel
                      ? _gold.withValues(alpha: 0.5)
                      : _purple.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isMaxLevel ? Icons.workspace_premium : Icons.upgrade,
                        color: isMaxLevel ? _gold : _purple,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isMaxLevel
                              ? 'MAXIMUM LEVEL'
                              : 'CREATURE LEVEL UPGRADE',
                          style: TextStyle(
                            color: isMaxLevel ? _gold : _purple,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      Text(
                        '$level / 250',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (isMaxLevel)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'This creature has reached its maximum level.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _gold,
                            fontSize: 11,
                            height: 1.5,
                          ),
                        ),
                      ),
                    )
                  else ...[
                    const Text(
                      'NEXT LEVEL COST',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 9),

                    Row(
                      children: [
                        const Icon(
                          Icons.monetization_on,
                          color: _gold,
                          size: 17,
                        ),
                        const SizedBox(width: 7),
                        const Expanded(
                          child: Text(
                            'Gold',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        Text(
                          '${player.gold} / $goldCost',
                          style: TextStyle(
                            color: player.gold >= goldCost
                                ? _gold
                                : const Color(0xFFFF6B81),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: _purple,
                          size: 17,
                        ),
                        const SizedBox(width: 7),
                        const Expanded(
                          child: Text(
                            'Essence',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        Text(
                          '${player.essence} / $essenceCost',
                          style: TextStyle(
                            color: player.essence >= essenceCost
                                ? _purple
                                : const Color(0xFFFF6B81),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),
                    const Divider(color: Colors.white12),
                    const SizedBox(height: 8),

                    const Text(
                      'STAT PREVIEW',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 9),

                    previewStat(
                      label: 'HP',
                      current: currentStats.maxHp,
                      next: nextStats.maxHp,
                      color: const Color(0xFFFF6B81),
                      icon: Icons.favorite,
                    ),
                    const SizedBox(height: 6),

                    previewStat(
                      label: 'ATK',
                      current: currentStats.attack,
                      next: nextStats.attack,
                      color: const Color(0xFFFFA726),
                      icon: Icons.gps_fixed,
                    ),
                    const SizedBox(height: 6),

                    previewStat(
                      label: 'DEF',
                      current: currentStats.defense,
                      next: nextStats.defense,
                      color: const Color(0xFF42A5F5),
                      icon: Icons.shield,
                    ),
                    const SizedBox(height: 6),

                    previewStat(
                      label: 'SPD',
                      current: currentStats.speed,
                      next: nextStats.speed,
                      color: _gold,
                      icon: Icons.flash_on,
                    ),

                    const SizedBox(height: 14),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: canUpgrade
                            ? () async {
                                final success = await widget.gameState
                                    .upgradeCreatureLevel(creature.id);

                                if (!context.mounted) return;

                                if (success) {
                                  currentLevel = level + 1;

                                  setPanelState(() {});
                                  setState(() {});
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${creature.name} upgraded to Level ${level + 1}!',
                                      ),
                                      backgroundColor: const Color(0xFF2E7D32),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Upgrade failed. Check your Gold and Essence.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _purple,
                          disabledBackgroundColor: Colors.white12,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'LEVEL UP  →  ${level + 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // CREATURE SKILLS
  // ============================================================

  Widget _buildCreatureSkills(Creature creature) {
    final skills = CreatureSkillData.getSkillsForCreature(creature.id);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: _gold, size: 18),
              SizedBox(width: 8),
              Text(
                'CREATURE SKILLS',
                style: TextStyle(
                  color: _gold,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          if (skills.isEmpty)
            const Text(
              'No skills available for this creature.',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            )
          else
            ...skills.asMap().entries.map((entry) {
              final index = entry.key;
              final skill = entry.value;

              final label = switch (index) {
                0 => 'SIGNATURE SKILL',
                1 => 'ULTIMATE SKILL',
                _ => 'ADDITIONAL SKILL ${index + 1}',
              };

              final accentColor = switch (index) {
                0 => _purple,
                1 => _gold,
                _ => const Color(0xFF80DEEA),
              };

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == skills.length - 1 ? 0 : 12,
                ),
                child: _buildSkillCard(
                  skill: skill,
                  label: label,
                  accentColor: accentColor,
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildSkillCard({
    required BattleSkill skill,
    required String label,
    required Color accentColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: accentColor,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            skill.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            skill.description,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _skillInfoBadge(_skillTypeName(skill.type), accentColor),
              _skillInfoBadge(
                'Target: ${_skillTargetName(skill.target)}',
                const Color(0xFF80DEEA),
              ),
              if (skill.type == SkillType.damage && skill.powerMultiplier > 0)
                _skillInfoBadge(
                  'Multiplier: ${skill.powerMultiplier}x',
                  const Color(0xFFFFA726),
                ),
              _skillInfoBadge(
                'Cooldown: ${skill.cooldown}',
                const Color(0xFF42A5F5),
              ),
              if (skill.essenceCost > 0)
                _skillInfoBadge('Essence: ${skill.essenceCost}', _gold),
              if (skill.defenseIgnoreRatio > 0)
                _skillInfoBadge(
                  'DEF Ignore: ${(skill.defenseIgnoreRatio * 100).round()}%',
                  const Color(0xFFFF6B81),
                ),
              if (skill.healMaxHpRatio > 0)
                _skillInfoBadge(
                  'Heal: ${(skill.healMaxHpRatio * 100).round()}% Max HP',
                  const Color(0xFF66BB6A),
                ),
              if (skill.shieldMaxHpRatio > 0)
                _skillInfoBadge(
                  'Shield: ${(skill.shieldMaxHpRatio * 100).round()}% Max HP',
                  const Color(0xFF42A5F5),
                ),
              if (skill.damageReductionRatio > 0)
                _skillInfoBadge(
                  'Damage Reduction: ${(skill.damageReductionRatio * 100).round()}%',
                  const Color(0xFF80DEEA),
                ),
              if (skill.selfHealDamageRatio > 0)
                _skillInfoBadge(
                  'Self Heal: ${(skill.selfHealDamageRatio * 100).round()}% Damage',
                  const Color(0xFF66BB6A),
                ),
              if (skill.bonusDamageAgainstMarked > 0)
                _skillInfoBadge(
                  'Bonus Mark Damage: ${(skill.bonusDamageAgainstMarked * 100).round()}%',
                  const Color(0xFFFFA726),
                ),
              if (skill.applyMark)
                _skillInfoBadge(
                  'Applies Mark: ${skill.markDuration} turns',
                  const Color(0xFFAB47BC),
                ),
              if (skill.removeDebuffCount > 0)
                _skillInfoBadge(
                  'Removes ${skill.removeDebuffCount} Debuff(s)',
                  const Color(0xFF66BB6A),
                ),
              if (skill.affectedStat != null && skill.statMultiplier > 0)
                _skillInfoBadge(
                  '${_skillStatName(skill.affectedStat!)} x${skill.statMultiplier} (${skill.effectDuration} turns)',
                  const Color(0xFF80DEEA),
                ),
              ...skill.selfStatEffects.map(
                (effect) => _skillInfoBadge(
                  'Self ${_skillStatName(effect.stat)} x${effect.multiplier} (${effect.duration} turns)',
                  const Color(0xFFAB47BC),
                ),
              ),
              ...skill.additionalStatEffects.map(
                (effect) => _skillInfoBadge(
                  '${_skillStatName(effect.stat)} x${effect.multiplier} (${effect.duration} turns)',
                  const Color(0xFF80DEEA),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _skillInfoBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _skillTypeName(SkillType type) {
    switch (type) {
      case SkillType.damage:
        return 'Damage';
      case SkillType.heal:
        return 'Heal';
      case SkillType.buff:
        return 'Buff';
      case SkillType.debuff:
        return 'Debuff';
    }
  }

  String _skillTargetName(SkillTarget target) {
    switch (target) {
      case SkillTarget.singleEnemy:
        return 'Single Enemy';
      case SkillTarget.allEnemies:
        return 'All Enemies';
      case SkillTarget.self:
        return 'Self';
      case SkillTarget.singleAlly:
        return 'Single Ally';
      case SkillTarget.allAllies:
        return 'All Allies';
    }
  }

  String _skillStatName(SkillStat stat) {
    switch (stat) {
      case SkillStat.attack:
        return 'ATK';
      case SkillStat.defense:
        return 'DEF';
      case SkillStat.speed:
        return 'SPD';
    }
  }

  Widget _buildCreatureStatRow({
    required IconData icon,
    required String label,
    required int value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.7,
              ),
            ),
          ),
          Text(
            value.toString(),
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.8)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

// ============================================================
// INVENTORY CREATURE CARD
// ============================================================

class _CreatureInventoryCard extends StatelessWidget {
  static const Color _nexusColor = Color(0xFF80DEEA);

  final Creature creature;
  final int count;
  final Color rarityColor;
  final bool isLimited;
  final bool isNexusExclusive;
  final CollaborationBadge? collaborationBadge;
  final VoidCallback onTap;
  final int level;
  final int exp;

  const _CreatureInventoryCard({
    required this.creature,
    required this.count,
    required this.rarityColor,
    required this.isLimited,
    required this.isNexusExclusive,
    required this.collaborationBadge,
    required this.onTap,
    required this.level,
    required this.exp,
  });

  @override
  Widget build(BuildContext context) {
    final isMaxLevel = level >= CreatureProgressionService.maxLevel;
    final isResourceLevel = level >= CreatureProgressionService.expMaxLevel;

    final requiredExp = isResourceLevel
        ? 1
        : CreatureProgressionService.requiredExpForNextLevel(level);

    final expProgress = isMaxLevel
        ? 1.0
        : isResourceLevel
        ? 0.0
        : (exp / requiredExp).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: rarityColor.withValues(alpha: 0.09), blurRadius: 10),
        ],
      ),
      child: Card(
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
                            size: 50,
                            color: Colors.white38,
                          ),
                        );
                      },
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black26,
                            Colors.transparent,
                            Colors.black38,
                          ],
                          stops: [0, 0.4, 1],
                        ),
                      ),
                    ),

                    // LIMITED / NEXUS + COLLABORATION BADGE
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isNexusExclusive)
                            _cardBadge(
                              'NEXUS',
                              _nexusColor,
                              const Color(0xFF171329),
                            )
                          else if (isLimited)
                            _cardBadge(
                              'LIMITED',
                              const Color(0xFF7B2CBF),
                              Colors.white,
                            ),
                          if (!isNexusExclusive &&
                              collaborationBadge != null) ...[
                            const SizedBox(height: 4),
                            _cardBadge(
                              collaborationBadge!.label,
                              collaborationBadge!.backgroundColor,
                              collaborationBadge!.textColor,
                            ),
                          ],
                        ],
                      ),
                    ),

                    Positioned(
                      bottom: 7,
                      left: 7,
                      child: CreatureRoleIcons(
                        primaryRole: creature.primaryRole,
                        secondaryRole: creature.secondaryRole,
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Text(
                          'x$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 7,
                      right: 7,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.open_in_full,
                          color: Colors.white70,
                          size: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF29203F), Color(0xFF211B38)],
                  ),
                ),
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
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: rarityColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            creature.rarity.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: rarityColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.bolt,
                          size: 12,
                          color: Color(0xFFFFD166),
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            creature.element,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white60,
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
                    const SizedBox(height: 7),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'LV. $level',
                          style: const TextStyle(
                            color: Color(0xFFB388FF),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isMaxLevel
                              ? 'MAX'
                              : isResourceLevel
                              ? 'GOLD + ESSENCE'
                              : '$exp/$requiredExp',
                          style: TextStyle(
                            color: isMaxLevel
                                ? const Color(0xFFFFD166)
                                : isResourceLevel
                                ? const Color(0xFF80DEEA)
                                : Colors.white54,
                            fontSize: 8,
                            fontWeight: isResourceLevel
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    if (!isResourceLevel) ...[
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: expProgress,
                          minHeight: 4,
                          backgroundColor: Colors.white12,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFB388FF),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardBadge(String label, Color background, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: background.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 8,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ============================================================
// INVENTORY STAT CARD
// ============================================================

class _InventoryStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const _InventoryStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFF211B38),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: accentColor, size: 19),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white54, fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// CREATURE DETAIL STAT
// ============================================================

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
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF211B38),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFFFD166), size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 8,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
