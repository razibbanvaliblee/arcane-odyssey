
import 'package:flutter/material.dart';

class BattleCardAnimation extends StatefulWidget {
  final Widget child;
  final int currentHp;
  final bool isAttacking;
  final bool isEnemy;

  const BattleCardAnimation({
    super.key,
    required this.child,
    required this.currentHp,
    required this.isAttacking,
    required this.isEnemy,
  });

  @override
  State<BattleCardAnimation> createState() =>
      _BattleCardAnimationState();
}

class _BattleCardAnimationState
    extends State<BattleCardAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  int _damage = 0;
  bool _showDamage = false;
  bool _isHealing = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void didUpdateWidget(covariant BattleCardAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.currentHp < oldWidget.currentHp) {
      _damage = oldWidget.currentHp - widget.currentHp;
      _isHealing = false;
      _showEffect();
    } else if (widget.currentHp > oldWidget.currentHp) {
      _damage = widget.currentHp - oldWidget.currentHp;
      _isHealing = true;
      _showEffect();
    }
  }

  Future<void> _showEffect() async {
    _showDamage = true;
    _controller.forward(from: 0);

    await Future.delayed(
      const Duration(milliseconds: 650),
    );

    if (!mounted) return;

    setState(() {
      _showDamage = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: widget.isAttacking
          ? Offset(widget.isEnemy ? -0.08 : 0.08, 0)
          : Offset.zero,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _controller.value;

          final shake = _showDamage
              ? (1 - progress) *
                  5 *
                  (progress < 0.5 ? 1 : -1)
              : 0.0;

          return Transform.translate(
            offset: Offset(shake, 0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                widget.child,

                if (_showDamage)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: (_isHealing
                                  ? Colors.greenAccent
                                  : Colors.redAccent)
                              .withValues(
                            alpha: (1 - progress) * 0.22,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                if (_showDamage)
                  Positioned(
                    top: 12 - (progress * 30),
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: (1 - progress).clamp(0.0, 1.0),
                        child: Text(
                          '${_isHealing ? '+' : '-'}$_damage',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _isHealing
                                ? Colors.greenAccent
                                : Colors.redAccent,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            shadows: const [
                              Shadow(
                                color: Colors.black,
                                blurRadius: 5,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
