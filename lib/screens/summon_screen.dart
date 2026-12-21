
import 'package:flutter/material.dart';

import '../models/summon_result_model.dart';
import '../models/rarity_model.dart';
import '../models/item_model.dart';
import '../services/game_state_service.dart';
import '../widgets/summon_animation.dart';
import '../services/audio_service.dart';

class SummonScreen extends StatefulWidget {
  final GameStateService gameState;
  final AudioService audioService;

  const SummonScreen({
    super.key,
    required this.gameState,
    required this.audioService,
  });

  @override
  State<SummonScreen> createState() => _SummonScreenState();
}

class _SummonScreenState extends State<SummonScreen> {
  bool _isSummoning = false;
    Future<void> _playRaritySfx(List<Creature> creatures) async {
    if (creatures.isEmpty) return;

    final rarities = creatures.map((creature) => creature.rarity);

    if (rarities.any((rarity) =>
        rarity == Rarity.legendary ||
        rarity == Rarity.mythical ||
        rarity == Rarity.divine ||
        rarity == Rarity.celestial)) {
      await widget.audioService.playSfx(
        'audio/sfx/summon_legendary.mp3',
      );
    } else if (rarities.any((rarity) =>
        rarity == Rarity.rare ||
        rarity == Rarity.epic)) {
      await widget.audioService.playSfx(
        'audio/sfx/summon_rare.mp3',
      );
    }
  }

  
Future<void> _performSummon(int quantity) async {
  if (_isSummoning) return;

  setState(() {
    _isSummoning = true;
  });

  try {
    // SFX ketika summon dimulai.
    await widget.audioService.playSfx(
      quantity == 1
          ? 'audio/sfx/summon_single.mp3'
          : 'audio/sfx/summon_multi.mp3',
    );

    final result = await widget.gameState.summon(
      quantity: quantity,
    );

    if (!mounted) return;

    // SFX berdasarkan rarity tertinggi yang diperoleh.
    await _playRaritySfx(result.creatures);

    if (!mounted) return;

    if (quantity == 1 && result.creatures.isNotEmpty) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black87,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            child: SummonAnimation(
              creature: result.creatures.first,
            ),
          );
        },
      );
    } else if (quantity == 10 && result.creatures.isNotEmpty) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black87,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(horizontal: 12),
            child: SummonMultiAnimation(
              creatures: result.creatures,
            ),
          );
        },
      );
    }

    if (!mounted) return;

    await _showSummonResults(result);
  } catch (error) {
    if (!mounted) return;

    final message = error is StateError
        ? error.message
        : 'Something went wrong. Please try again.';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.toString()),
        backgroundColor: Colors.redAccent,
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        _isSummoning = false;
      });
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
    }
  }

  Widget _creatureImage({
    required String imagePath,
    double size = 150,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF19172D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF7653B5),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.asset(
          imagePath,
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFD166),
                size: 40,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildResultCard(Creature creature) {
    final rarityColor = _rarityColor(creature.rarity);

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF292344),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: rarityColor.withValues(alpha: 0.8),
          width: 1.4,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Center(
              child: _creatureImage(
                imagePath: creature.imagePath,
                size: 90,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            creature.name,
            textAlign: TextAlign.center,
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
            creature.rarity.displayName.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: rarityColor,
              fontWeight: FontWeight.bold,
              fontSize: 9,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            creature.element,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleResult(Creature creature) {
    final rarityColor = _rarityColor(creature.rarity);

    return LayoutBuilder(
      builder: (context, constraints) {
        final imageSize = (constraints.maxHeight * 0.78)
            .clamp(90.0, 155.0);

        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF292344),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: rarityColor,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Center(
                  child: _creatureImage(
                    imagePath: creature.imagePath,
                    size: imageSize,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 6,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'YOU SUMMONED',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      creature.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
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
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(
                          Icons.bolt,
                          color: Color(0xFFFFD166),
                          size: 17,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            creature.element,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'POWER: ${creature.power}',
                      style: const TextStyle(
                        color: Color(0xFFFFD166),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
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

  Future<void> _showSummonResults(SummonResult result) async {
    final isSingleSummon = result.creatures.length == 1;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final screenSize = MediaQuery.of(dialogContext).size;

        final dialogWidth = screenSize.width * 0.84;
        final dialogHeight =
            (screenSize.height * 0.88).clamp(260.0, 430.0);

        return Dialog(
          backgroundColor: const Color(0xFF19172D),
          insetPadding: const EdgeInsets.all(12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(
              color: Color(0xFF7653B5),
              width: 1.2,
            ),
          ),
          child: SizedBox(
            width: dialogWidth,
            height: dialogHeight,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        color: Color(0xFFFFD166),
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'SUMMON RESULTS',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.auto_awesome,
                        color: Color(0xFFFFD166),
                        size: 22,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${result.creatures.length} CREATURES DISCOVERED',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Divider(
                    color: Color(0xFF3C2D61),
                    height: 1,
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: isSingleSummon
                        ? _buildSingleResult(
                            result.creatures.first,
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(2),
                            itemCount: result.creatures.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 0.83,
                            ),
                            itemBuilder: (context, index) {
                              return _buildResultCard(
                                result.creatures[index],
                              );
                            },
                          ),
                  ),
                  if (result.essenceGained > 0) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF292044),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF7653B5),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: Color(0xFFB58AFF),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '+${result.essenceGained} Essence',
                            style: const TextStyle(
                              color: Color(0xFFB58AFF),
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF7653B5),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'CONTINUE',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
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

  Widget _buildGatePanel() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF131226),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF3C2D61),
          width: 1.2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 105,
            height: 105,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF292044),
              border: Border.all(
                color: const Color(0xFF7653B5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFB58AFF).withValues(alpha: 0.15),
                  blurRadius: 25,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_awesome,
              size: 62,
              color: Color(0xFFB58AFF),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'ARCANE GATE',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Open the gate and discover magical creatures.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white60,
              fontSize: 13,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFD166),
                size: 14,
              ),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'May fortune guide your summoning...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white38,
                    fontStyle: FontStyle.italic,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummonControls(dynamic player) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF131226),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF3C2D61),
          width: 1.2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF292044),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF7653B5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.monetization_on,
                  color: Color(0xFFFFD166),
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  '${player.gold} Gold',
                  style: const TextStyle(
                    color: Color(0xFFFFD166),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _summonButton(
            title: 'SUMMON x1',
            subtitle: 'Summon one creature',
            price: '10 GOLD',
            icon: Icons.auto_awesome,
            enabled: !_isSummoning && player.gold >= 10,
            onPressed: () => _performSummon(1),
          ),
          const SizedBox(height: 10),
          _summonButton(
            title: 'SUMMON x10',
            subtitle: 'Summon ten creatures',
            price: '100 GOLD',
            icon: Icons.stars,
            enabled: !_isSummoning && player.gold >= 100,
            onPressed: () => _performSummon(10),
          ),
          if (_isSummoning) ...[
            const SizedBox(height: 12),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Color(0xFFB58AFF),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Opening the Arcane Gate...',
              style: TextStyle(
                color: Colors.white60,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _summonButton({
    required String title,
    required String subtitle,
    required String price,
    required IconData icon,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF292044),
          disabledBackgroundColor: const Color(0xFF19172D),
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white38,
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(
              color: Color(0xFF7653B5),
              width: 1.2,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFFB58AFF),
              size: 30,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              price,
              style: const TextStyle(
                color: Color(0xFFFFD76A),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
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
          backgroundColor: const Color(0xFF0B0B18),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B0B18),
            foregroundColor: Colors.white,
            title: const Text(
              'SUMMON',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: _buildGatePanel(),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    flex: 6,
                    child: _buildSummonControls(player),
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
