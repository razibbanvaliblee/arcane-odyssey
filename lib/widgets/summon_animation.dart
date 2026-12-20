
import 'package:flutter/material.dart';

import '../models/item_model.dart';
import '../models/rarity_model.dart';

class SummonAnimation extends StatefulWidget {
  final Creature creature;

  const SummonAnimation({
    super.key,
    required this.creature,
  });

  @override
  State<SummonAnimation> createState() => _SummonAnimationState();
}

class _SummonAnimationState extends State<SummonAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _revealed = false;

  Color get _rarityColor {
    switch (widget.creature.rarity) {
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
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _revealed = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenHeight = MediaQuery.sizeOf(context).height;
        final compact = screenHeight < 750;

        final portalSize = compact ? 165.0 : 195.0;
        final imageSize = compact ? 135.0 : 160.0;

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final progress = _controller.value;
            final revealProgress =
                ((progress - 0.55) / 0.45).clamp(0.0, 1.0);

            final glow = 0.25 + (progress * 0.75);
            final scale = 0.65 + (revealProgress * 0.35);

            return Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight,
                maxWidth: 420,
              ),
              padding: EdgeInsets.all(compact ? 16 : 24),
              decoration: BoxDecoration(
                color: const Color(0xFF100D20),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _rarityColor.withValues(alpha: 0.7),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _rarityColor.withValues(alpha: glow * 0.35),
                    blurRadius: 35,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _revealed
                          ? 'SUMMON COMPLETE'
                          : 'ARCANE SUMMONING',
                      style: TextStyle(
                        color: _rarityColor,
                        fontSize: compact ? 15 : 17,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: compact ? 12 : 24),
                    SizedBox(
                      height: portalSize,
                      width: portalSize,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Transform.rotate(
                            angle: progress * 3.14159 * 2,
                            child: Container(
                              width: portalSize * 0.9,
                              height: portalSize * 0.9,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _rarityColor.withValues(
                                    alpha: 0.25 + progress * 0.65,
                                  ),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _rarityColor.withValues(
                                      alpha: glow * 0.35,
                                    ),
                                    blurRadius: 25,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.auto_awesome,
                                color: _rarityColor.withValues(alpha: 0.8),
                                size: 36,
                              ),
                            ),
                          ),
                          Container(
                            width: portalSize * 0.65,
                            height: portalSize * 0.65,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  _rarityColor.withValues(
                                    alpha: 0.65 * glow,
                                  ),
                                  _rarityColor.withValues(alpha: 0.08),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                          if (_revealed)
                            Transform.scale(
                              scale: scale,
                              child: Image.asset(
                                widget.creature.imagePath,
                                width: imageSize,
                                height: imageSize,
                                fit: BoxFit.contain,
                                errorBuilder: (
                                  context,
                                  error,
                                  stackTrace,
                                ) {
                                  return Icon(
                                    Icons.auto_awesome,
                                    color: _rarityColor,
                                    size: 90,
                                  );
                                },
                              ),
                            )
                          else
                            Icon(
                              Icons.auto_awesome,
                              color: _rarityColor,
                              size: 65 + (progress * 20),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: compact ? 12 : 20),
                    if (_revealed) ...[
                      Text(
                        widget.creature.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: compact ? 20 : 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.creature.rarity.displayName.toUpperCase(),
                        style: TextStyle(
                          color: _rarityColor,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${widget.creature.element} • POWER ${widget.creature.power}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      SizedBox(height: compact ? 14 : 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _rarityColor,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                          child: const Text(
                            'CONTINUE',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      const Text(
                        'The Arcane Gate is opening...',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          _controller.stop();
                          _controller.value = 1;

                          setState(() {
                            _revealed = true;
                          });
                        },
                        child: const Text(
                          'SKIP',
                          style: TextStyle(
                            color: Colors.white54,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
