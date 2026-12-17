
import 'package:flutter/material.dart';

import '../models/summon_result_model.dart';
import '../models/rarity_model.dart';
import '../services/game_state_service.dart';

class SummonScreen extends StatefulWidget {
  final GameStateService gameState;

  const SummonScreen({
    super.key,
    required this.gameState,
  });

  @override
  State<SummonScreen> createState() => _SummonScreenState();
}

class _SummonScreenState extends State<SummonScreen> {
  bool _isSummoning = false;

  Future<void> _performSummon(int quantity) async {
    if (_isSummoning) return;

    setState(() {
      _isSummoning = true;
    });

    try {
      final result = await widget.gameState.summon(
        quantity: quantity,
      );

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
                size: 50,
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showSummonResults(SummonResult result) async {
    final isSingleSummon = result.creatures.length == 1;
    final imageSize = isSingleSummon ? 150.0 : 110.0;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF19172D),
          title: const Text(
            'SUMMON RESULTS',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: Colors.white,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final creature in result.creatures)
                    Card(
                      color: const Color(0xFF292344),
                      margin: const EdgeInsets.only(bottom: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: const BorderSide(
                          color: Color(0xFF7653B5),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            _creatureImage(
                              imagePath: creature.imagePath,
                              size: imageSize,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              creature.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              creature.rarity.displayName.toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFFFFD166),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              creature.element,
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (result.essenceGained > 0) ...[
                    const SizedBox(height: 15),
                    Text(
                      '+${result.essenceGained} Essence',
                      style: const TextStyle(
                        color: Color(0xFFB58AFF),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('CONTINUE'),
            ),
          ],
        );
      },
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.monetization_on,
                        color: Color(0xFFFFD166),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${player.gold} Gold',
                        style: const TextStyle(
                          color: Color(0xFFFFD166),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  const Icon(
                    Icons.auto_awesome,
                    size: 90,
                    color: Color(0xFFB58AFF),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'ARCANE GATE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Open the gate and discover magical creatures.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 35),

                  _summonButton(
                    title: 'SUMMON x1',
                    subtitle: 'Summon one creature',
                    price: '10 GOLD',
                    icon: Icons.auto_awesome,
                    enabled: !_isSummoning && player.gold >= 10,
                    onPressed: () => _performSummon(1),
                  ),

                  const SizedBox(height: 16),

                  _summonButton(
                    title: 'SUMMON x10',
                    subtitle: 'Summon ten creatures',
                    price: '100 GOLD',
                    icon: Icons.stars,
                    enabled: !_isSummoning && player.gold >= 100,
                    onPressed: () => _performSummon(10),
                  ),

                  if (_isSummoning) ...[
                    const SizedBox(height: 25),
                    const CircularProgressIndicator(
                      color: Color(0xFFB58AFF),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Opening the Arcane Gate...',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ],

                  const SizedBox(height: 40),

                  const Text(
                    'May fortune guide your summoning...',
                    style: TextStyle(
                      color: Colors.white38,
                      fontStyle: FontStyle.italic,
                      fontSize: 12,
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
          padding: const EdgeInsets.all(18),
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
              size: 35,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              price,
              style: const TextStyle(
                color: Color(0xFFFFD76A),
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
