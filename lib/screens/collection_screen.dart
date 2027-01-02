import 'package:flutter/material.dart';

import '../data/collaboration_badge_data.dart';
import '../data/item_data.dart';
import '../data/limited_creature_data.dart';
import '../data/limited_event_data.dart';
import '../data/nexus_exchange_data.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';
import '../services/game_state_service.dart';
import '../widgets/creature_role_icons.dart';
import '../data/eternal_creature_data.dart';
import '../widgets/azariel_animated_artwork.dart';
import '../data/abyssal_exchange_data.dart';
import '../widgets/eclipse_animated_artwork.dart';
import '../widgets/sylvaria_animated_artwork.dart';
import '../widgets/vaelora_animated_artwork.dart';

class CollectionScreen extends StatefulWidget {
  final GameStateService gameState;

  const CollectionScreen({super.key, required this.gameState});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  Rarity? _selectedRarity;

  static const Color _background = Color(0xFF171329);
  static const Color _panel = Color(0xFF211B38);
  static const Color _accent = Color(0xFFFFD166);
  static const Color _purple = Color(0xFFB388FF);

  List<Creature> get _allCreatures {
    final creatures = [
      ...ItemData.creatures,
      ...LimitedCreatureData.creatures.map((item) => item.creature),
      ...LimitedEventData.allEventCreatures,
      ...NexusExchangeData.rewards.map((item) => item.creature),
      ...EternalCreatureData.creatures,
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
        final allCreatures = _allCreatures;

        final discoveredCreatures = allCreatures
            .where(
              (creature) => (player.creatureCollection[creature.id] ?? 0) > 0,
            )
            .length;

        final totalCreatures = allCreatures.length;

        final progress = totalCreatures == 0
            ? 0.0
            : discoveredCreatures / totalCreatures;

        final filteredCreatures =
            allCreatures.where((creature) {
              if (_selectedRarity != null &&
                  creature.rarity != _selectedRarity) {
                return false;
              }

              return true;
            }).toList()..sort((a, b) {
              final rarityComparison = b.rarity.index.compareTo(a.rarity.index);

              if (rarityComparison != 0) {
                return rarityComparison;
              }

              return b.power.compareTo(a.power);
            });

        return SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 225,
                child: _buildSidePanel(
                  discovered: discoveredCreatures,
                  total: totalCreatures,
                  progress: progress,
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
                  player.creatureCollection,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // SIDE PANEL
  // ============================================================

  Widget _buildSidePanel({
    required int discovered,
    required int total,
    required double progress,
  }) {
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
                  color: _accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _accent.withValues(alpha: 0.4)),
                ),
                child: const Icon(Icons.auto_awesome, color: _accent, size: 18),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AETHERION',
                      style: TextStyle(
                        color: _accent,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'COLLECTION',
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
          _buildSectionLabel('COLLECTION PROGRESS'),
          const SizedBox(height: 9),
          _buildProgressCard(
            discovered: discovered,
            total: total,
            progress: progress,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.filter_list_rounded, color: _accent, size: 15),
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
                    color: _accent,
                    onTap: () {
                      setState(() {
                        _selectedRarity = null;
                      });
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

  // ============================================================
  // PROGRESS CARD
  // ============================================================

  Widget _buildProgressCard({
    required int discovered,
    required int total,
    required double progress,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          colors: [Color(0xFF35264F), Color(0xFF211B38)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: _accent.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: _purple.withValues(alpha: 0.1),
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: _accent, size: 13),
              SizedBox(width: 6),
              Text(
                'DISCOVERED',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$discovered',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  ' / $total',
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(_accent),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Collection Progress',
                style: TextStyle(color: Colors.white60, fontSize: 9),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: _accent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // RARITY FILTER
  // ============================================================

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
    Map<String, int> collection,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 33,
                height: 33,
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.grid_view_rounded,
                  color: _accent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CREATURE ENCYCLOPEDIA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Discover the creatures of Aetherion',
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
                  border: Border.all(color: _accent.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.pets, color: _accent, size: 13),
                    const SizedBox(width: 6),
                    Text(
                      '${creatures.length} CREATURES',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: creatures.isEmpty
                ? const Center(
                    child: Text(
                      'No creatures found.',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.only(bottom: 8, right: 4),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.82,
                        ),
                    itemCount: creatures.length,
                    itemBuilder: (context, index) {
                      final creature = creatures[index];
                      final isDiscovered = (collection[creature.id] ?? 0) > 0;
                      final isLimited = _isLimited(creature.id);
                      final isNexusExclusive = _isNexusExclusive(creature.id);
                      final collaborationBadge =
                          CollaborationBadgeData.getBadge(creature.id);

                      return _CollectionCreatureCard(
                        creature: creature,
                        isDiscovered: isDiscovered,
                        isLimited: isLimited,
                        isNexusExclusive: isNexusExclusive,
                        collaborationBadge: collaborationBadge,
                        rarityColor: _rarityColor(creature.rarity),
                        onTap: isDiscovered
                            ? () => _showCreatureDetails(
                                context,
                                creature,
                                isLimited: isLimited,
                                isNexusExclusive: isNexusExclusive,
                                collaborationBadge: collaborationBadge,
                              )
                            : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CREATURE DETAILS
  // ============================================================

  void _showCreatureDetails(
    BuildContext context,
    Creature creature, {
    required bool isLimited,
    required bool isNexusExclusive,
    required CollaborationBadge? collaborationBadge,
  }) {
    final rarityColor = _rarityColor(creature.rarity);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: _background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: rarityColor.withValues(alpha: 0.5)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650, maxHeight: 420),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child:
                        creature.id == 'eternal_001' ||
                            creature.id == 'eternal_002' ||
                            creature.id == 'eternal_003'
                        ? OverflowBox(
                            minWidth: 0,
                            maxWidth: double.infinity,
                            minHeight: 0,
                            maxHeight: double.infinity,
                            alignment: Alignment.center,
                            child: SizedBox(
                              width: 330,
                              height: 330,
                              child: creature.id == 'eternal_001'
                                  ? AzarielAnimatedArtwork(
                                      imagePath: creature.imagePath,
                                      fit: BoxFit.contain,
                                    )
                                  : creature.id == 'eternal_002'
                                  ? SylvariaAnimatedArtwork(
                                      imagePath: creature.imagePath,
                                      fit: BoxFit.contain,
                                    )
                                  : VaeloraAnimatedArtwork(
                                      imagePath: creature.imagePath,
                                      fit: BoxFit.contain,
                                    ),
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: creature.id.startsWith('eclipse_lost_souls_')
                                ? EclipseAnimatedArtwork(
                                    imagePath: creature.imagePath,
                                    creatureId: creature.id,
                                    fit: BoxFit.cover,
                                  )
                                : Image.asset(
                                    creature.imagePath,
                                    height: 330,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 330,
                                        color: _panel,
                                        child: const Icon(
                                          Icons.pets,
                                          size: 65,
                                          color: Colors.white38,
                                        ),
                                      );
                                    },
                                  ),
                          ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                creature.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                Navigator.pop(dialogContext);
                              },
                              icon: const Icon(
                                Icons.close,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 7,
                          runSpacing: 6,
                          children: [
                            _detailBadge(
                              creature.rarity.displayName.toUpperCase(),
                              rarityColor,
                            ),
                            if (isNexusExclusive)
                              _detailBadge('SHATTERED NEXUS', _purple)
                            else ...[
                              if (isLimited) _detailBadge('LIMITED', _accent),
                              if (collaborationBadge != null)
                                _detailBadge(
                                  collaborationBadge.label,
                                  collaborationBadge.backgroundColor,
                                  textColor: collaborationBadge.textColor,
                                  backgroundColor: collaborationBadge
                                      .backgroundColor
                                      .withValues(alpha: 0.2),
                                ),
                            ],
                            CreatureRoleIcons(
                              primaryRole: creature.primaryRole,
                              secondaryRole: creature.secondaryRole,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Text(
                              creature.description,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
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
                      ],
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

  Widget _detailBadge(
    String label,
    Color color, {
    Color? textColor,
    Color? backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor ?? color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

// ============================================================
// COLLECTION CREATURE CARD
// ============================================================

class _CollectionCreatureCard extends StatelessWidget {
  final Creature creature;
  final bool isDiscovered;
  final bool isLimited;
  final bool isNexusExclusive;
  final CollaborationBadge? collaborationBadge;
  final Color rarityColor;
  final VoidCallback? onTap;

  const _CollectionCreatureCard({
    required this.creature,
    required this.isDiscovered,
    required this.isLimited,
    required this.isNexusExclusive,
    required this.collaborationBadge,
    required this.rarityColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          if (isDiscovered)
            BoxShadow(
              color: rarityColor.withValues(alpha: 0.09),
              blurRadius: 10,
            ),
        ],
      ),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: const Color(0xFF211B38),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isDiscovered
                ? rarityColor.withValues(alpha: 0.7)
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
                              size: 45,
                              color: Colors.white38,
                            ),
                          );
                        },
                      )
                    else
                      ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                          Color(0xFF11101A),
                          BlendMode.srcIn,
                        ),
                        child: Image.asset(
                          creature.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const ColoredBox(
                              color: Color(0xFF171329),
                              child: Icon(
                                Icons.pets,
                                size: 45,
                                color: Colors.white12,
                              ),
                            );
                          },
                        ),
                      ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black26,
                            Colors.transparent,
                            Colors.black45,
                          ],
                          stops: [0, 0.4, 1],
                        ),
                      ),
                    ),
                    if (!isDiscovered)
                      Container(
                        color: Colors.black.withValues(alpha: 0.4),
                        child: const Center(
                          child: Icon(
                            Icons.lock,
                            color: Colors.white70,
                            size: 28,
                          ),
                        ),
                      ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: _cardBadge(
                        isDiscovered ? 'FOUND' : 'UNKNOWN',
                        isDiscovered
                            ? const Color(0xFF245B46)
                            : Colors.black.withValues(alpha: 0.8),
                        Colors.white,
                      ),
                    ),

                    // COLLABORATION BADGES
                    if (isNexusExclusive)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: _cardBadge(
                          'NEXUS',
                          const Color(0xFF6A3D9A),
                          Colors.white,
                        ),
                      )
                    else if (isLimited || collaborationBadge != null)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isLimited)
                              _cardBadge(
                                'LIMITED',
                                const Color(0xFF7B2CBF),
                                Colors.white,
                              ),
                            if (isLimited && collaborationBadge != null)
                              const SizedBox(height: 4),
                            if (collaborationBadge != null)
                              _cardBadge(
                                collaborationBadge!.label,
                                collaborationBadge!.backgroundColor,
                                collaborationBadge!.textColor,
                              ),
                          ],
                        ),
                      ),

                    if (isDiscovered)
                      Positioned(
                        bottom: 7,
                        left: 7,
                        child: CreatureRoleIcons(
                          primaryRole: creature.primaryRole,
                          secondaryRole: creature.secondaryRole,
                        ),
                      ),
                    if (isDiscovered)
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
                      isDiscovered ? creature.name : 'Unknown Creature',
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
                            color: isDiscovered ? rarityColor : Colors.white30,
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
                              color: isDiscovered
                                  ? rarityColor
                                  : Colors.white38,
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
                        Icon(
                          isDiscovered ? Icons.bolt : Icons.lock_outline,
                          size: 12,
                          color: isDiscovered
                              ? const Color(0xFFFFD166)
                              : Colors.white38,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            isDiscovered ? creature.element : '???',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 9,
                            ),
                          ),
                        ),
                        if (isDiscovered)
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
        ),
      ),
    );
  }

  Widget _cardBadge(String label, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: background.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 8,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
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
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF211B38),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFFFD166), size: 20),
          const SizedBox(height: 5),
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
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 8),
          ),
        ],
      ),
    );
  }
}
