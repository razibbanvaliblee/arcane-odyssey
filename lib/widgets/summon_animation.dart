
import 'package:flutter/material.dart';

import '../models/item_model.dart';
import '../models/rarity_model.dart';

// ============================================================
// SUMMON X1
// ============================================================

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

  Color get _rarityColor => summonRarityColor(widget.creature.rarity);

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _revealed = true);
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
        final compact = MediaQuery.sizeOf(context).height < 750;
        final portalSize = compact ? 165.0 : 195.0;
        final imageSize = compact ? 135.0 : 160.0;

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final progress = _controller.value;
            final revealProgress =
                ((progress - 0.55) / 0.45).clamp(0.0, 1.0);
            final glow = 0.25 + (progress * 0.75);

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
                      _revealed ? 'SUMMON COMPLETE' : 'ARCANE SUMMONING',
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
                              scale: 0.65 + (revealProgress * 0.35),
                              child: Image.asset(
                                widget.creature.imagePath,
                                width: imageSize,
                                height: imageSize,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => Icon(
  Icons.auto_awesome,
  color: _rarityColor,
  size: 90,
),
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
                            padding: const EdgeInsets.symmetric(vertical: 14),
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
                          setState(() => _revealed = true);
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

// ============================================================
// SUMMON X10 - MULTI REVEAL
// ============================================================


class SummonMultiAnimation extends StatefulWidget {
  final List<Creature> creatures;

  const SummonMultiAnimation({
    super.key,
    required this.creatures,
  });

  @override
  State<SummonMultiAnimation> createState() =>
      _SummonMultiAnimationState();
}

class _SummonMultiAnimationState extends State<SummonMultiAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _skipped = false;

  int get _revealedCount {
    if (_skipped) return widget.creatures.length;

    final progress = ((_controller.value - 0.18) / 0.82)
        .clamp(0.0, 1.0);

    return (progress * widget.creatures.length).ceil();
  }

  bool get _isComplete =>
      _skipped || _controller.status == AnimationStatus.completed;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4300),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _skip() {
    _controller.stop();
    setState(() {
      _skipped = true;
    });
  }

  Widget _buildCreatureCard(Creature creature, int index) {
    final rarity = creature.rarity;
    final color = summonRarityColor(rarity);

    final isSpecial =
        rarity == Rarity.divine || rarity == Rarity.celestial;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFF211A39),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color,
          width: isSpecial ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(
              alpha: isSpecial ? 0.45 : 0.16,
            ),
            blurRadius: isSpecial ? 18 : 7,
            spreadRadius: isSpecial ? 2 : 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Image.asset(
              creature.imagePath,
              width: double.infinity,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(
                Icons.auto_awesome,
                color: color,
                size: 32,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            creature.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            rarity.displayName.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 8,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHiddenCard(int index) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF171329),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF7653B5).withValues(alpha: 0.55),
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.question_mark,
          color: Color(0xFF7653B5),
          size: 30,
        ),
      ),
    );
  }

  Widget _buildBottomButton(bool complete) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: complete
            ? () => Navigator.of(context).pop()
            : _skip,
        style: ElevatedButton.styleFrom(
          backgroundColor: complete
              ? const Color(0xFF7653B5)
              : const Color(0xFF292044),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: complete
                  ? const Color(0xFFB58AFF)
                  : const Color(0xFF7653B5),
            ),
          ),
        ),
        child: Text(
          complete ? 'CONTINUE' : 'SKIP ALL',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenHeight = MediaQuery.sizeOf(context).height;
        final compact = screenHeight < 750;

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final revealed = _revealedCount;
            final complete = _isComplete;

            return Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight,
                maxWidth: 460,
              ),
              padding: EdgeInsets.all(compact ? 12 : 18),
              decoration: BoxDecoration(
                color: const Color(0xFF100D20),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFFB58AFF),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFB58AFF).withValues(alpha: 0.25),
                    blurRadius: 30,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        color: Color(0xFFFFD166),
                        size: 19,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'MULTI SUMMON',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.auto_awesome,
                        color: Color(0xFFFFD166),
                        size: 19,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    complete
                        ? '10 CREATURES REVEALED'
                        : '$revealed / ${widget.creatures.length} CREATURES REVEALED',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Area animasi dan grid.
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!complete) ...[
                            SizedBox(
                              height: compact ? 75 : 95,
                              child: Center(
                                child: Transform.rotate(
                                  angle: _controller.value * 6.28318,
                                  child: Container(
                                    width: compact ? 68 : 85,
                                    height: compact ? 68 : 85,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFB58AFF),
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFB58AFF)
                                              .withValues(alpha: 0.5),
                                          blurRadius: 25,
                                          spreadRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.auto_awesome,
                                      color: Color(0xFFFFD166),
                                      size: 42,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],

                          GridView.builder(
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            itemCount: widget.creatures.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              crossAxisSpacing: 6,
                              mainAxisSpacing: 7,
                              childAspectRatio: 0.68,
                            ),
                            itemBuilder: (context, index) {
                              if (index < revealed) {
                                return _buildCreatureCard(
                                  widget.creatures[index],
                                  index,
                                );
                              }

                              return _buildHiddenCard(index);
                            },
                          ),
                          const SizedBox(height: 10),
                          Text(
                            complete
                                ? 'Your summons have been revealed!'
                                : 'The Arcane Gate is revealing your creatures...',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: complete
                                  ? const Color(0xFFFFD166)
                                  : Colors.white60,
                              fontSize: 11,
                              fontWeight: complete
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Tombol selalu terlihat di bawah.
                  const SizedBox(height: 10),
                  _buildBottomButton(complete),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ============================================================
// SHARED RARITY COLORS
// ============================================================

Color summonRarityColor(Rarity rarity) {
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
