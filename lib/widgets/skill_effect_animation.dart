
import 'package:flutter/material.dart';

import '../models/battle_skill.dart';

class SkillEffectAnimation extends StatefulWidget {
  final Widget child;
  final String element;
  final SkillType type;
  final bool isUltimate;
  final int trigger;

  const SkillEffectAnimation({
    super.key,
    required this.child,
    required this.element,
    required this.type,
    required this.isUltimate,
    required this.trigger,
  });

  @override
  State<SkillEffectAnimation> createState() =>
      _SkillEffectAnimationState();
}

class _SkillEffectAnimationState extends State<SkillEffectAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Color get _elementColor {
    switch (widget.element.toLowerCase()) {
      case 'fire':
        return const Color(0xFFFF5722);
      case 'water':
        return const Color(0xFF29B6F6);
      case 'nature':
        return const Color(0xFF66BB6A);
      case 'earth':
        return const Color(0xFFBCAAA4);
      case 'lightning':
        return const Color(0xFFFFD740);
      case 'ice':
        return const Color(0xFF80DEEA);
      case 'light':
        return const Color(0xFFFFF176);
      case 'dark':
        return const Color(0xFFAB47BC);
      case 'holy':
        return const Color(0xFFFFD700);
      case 'aether':
        return const Color(0xFF9C7CFF);
      default:
        return Colors.white;
    }
  }

  IconData get _elementIcon {
    switch (widget.element.toLowerCase()) {
      case 'fire':
        return Icons.local_fire_department;
      case 'water':
        return Icons.water_drop;
      case 'nature':
        return Icons.eco;
      case 'earth':
        return Icons.landscape;
      case 'lightning':
        return Icons.bolt;
      case 'ice':
        return Icons.ac_unit;
      case 'light':
        return Icons.wb_sunny;
      case 'dark':
        return Icons.dark_mode;
      case 'holy':
        return Icons.auto_awesome;
      case 'aether':
        return Icons.blur_on;
      default:
        return Icons.auto_awesome;
    }
  }

  String get _effectLabel {
    switch (widget.type) {
      case SkillType.damage:
        return 'DAMAGE';
      case SkillType.heal:
        return 'HEAL';
      case SkillType.buff:
        return 'BUFF';
      case SkillType.debuff:
        return 'DEBUFF';
    }
  }

  Color get _effectColor {
    switch (widget.type) {
      case SkillType.damage:
        return _elementColor;
      case SkillType.heal:
        return const Color(0xFF69F0AE);
      case SkillType.buff:
        return const Color(0xFF40C4FF);
      case SkillType.debuff:
        return const Color(0xFFEA80FC);
    }
  }

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.isUltimate ? 1450 : 1050,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant SkillEffectAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.trigger != oldWidget.trigger &&
        widget.trigger > 0) {
      _controller.duration = Duration(
        milliseconds: widget.isUltimate ? 1450 : 1050,
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        if (widget.trigger > 0)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final progress = _controller.value;
                  final opacity =
                      (1 - progress).clamp(0.0, 1.0);

                  final scale = widget.isUltimate
                      ? 0.55 + progress * 1.5
                      : 0.65 + progress * 1.0;

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Elemental glow.
                      Opacity(
                        opacity: opacity *
                            (widget.isUltimate ? 0.55 : 0.35),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: RadialGradient(
                              colors: [
                                _effectColor.withValues(alpha: 0.75),
                                _effectColor.withValues(alpha: 0.25),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Expanding magical ring.
                      Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: opacity,
                          child: Container(
                            width: widget.isUltimate ? 100 : 70,
                            height: widget.isUltimate ? 100 : 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _effectColor,
                                width: widget.isUltimate ? 4 : 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _effectColor.withValues(
                                    alpha: 0.7,
                                  ),
                                  blurRadius:
                                      widget.isUltimate ? 28 : 16,
                                  spreadRadius: 3,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Element symbol.
                      Transform.scale(
                        scale: 0.7 + (1 - progress) * 0.65,
                        child: Opacity(
                          opacity: opacity,
                          child: Icon(
                            _elementIcon,
                            size: widget.isUltimate ? 58 : 42,
                            color: _effectColor,
                            shadows: [
                              Shadow(
                                color: _effectColor,
                                blurRadius:
                                    widget.isUltimate ? 30 : 18,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Skill type indicator.
                      Positioned(
                        bottom: 12,
                        child: Opacity(
                          opacity: opacity,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _effectColor,
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              widget.isUltimate
                                  ? 'ULTIMATE • $_effectLabel'
                                  : 'SIGNATURE • $_effectLabel',
                              style: TextStyle(
                                color: _effectColor,
                                fontSize: 8,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Magical particles.
                      ...List.generate(4, (index) {
                        final angle =
                            (index * 1.5708) + progress * 3.1416;
                        final distance =
                            (widget.isUltimate ? 55.0 : 38.0) *
                                progress;

                        return Transform.translate(
                          offset: Offset(
                            distance * _cos(angle),
                            distance * _sin(angle),
                          ),
                          child: Opacity(
                            opacity: opacity,
                            child: Icon(
                              _elementIcon,
                              size: widget.isUltimate ? 17 : 12,
                              color: _effectColor,
                            ),
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  double _cos(double value) {
    // Sudut partikel dibatasi pada posisi sederhana.
    return switch (value % 6.2832) {
      final v when v < 0.7854 => 1,
      final v when v < 2.3562 => 0,
      final v when v < 3.9270 => -1,
      final v when v < 5.4978 => 0,
      _ => 1,
    };
  }

  double _sin(double value) {
    return switch (value % 6.2832) {
      final v when v < 0.7854 => 0,
      final v when v < 2.3562 => 1,
      final v when v < 3.9270 => 0,
      final v when v < 5.4978 => -1,
      _ => 0,
    };
  }
}
