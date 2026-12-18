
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
