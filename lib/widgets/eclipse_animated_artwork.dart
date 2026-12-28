import 'dart:math' as math;

import 'package:flutter/material.dart';

class EclipseAnimatedArtwork extends StatefulWidget {
  final String imagePath;
  final String creatureId;
  final BoxFit fit;

  const EclipseAnimatedArtwork({
    super.key,
    required this.imagePath,
    required this.creatureId,
    this.fit = BoxFit.cover,
  });

  Color get primaryColor {
    switch (creatureId) {
      // Kaelen - Crimson / Scarlet
      case 'eclipse_lost_souls_001':
        return const Color(0xFFB71C1C);

      // Nerissa - Cyan / Aqua
      case 'eclipse_lost_souls_002':
        return const Color(0xFF42D9E8);

      // Orvath - Emerald / Green
      case 'eclipse_lost_souls_003':
        return const Color(0xFF168B45);

      default:
        return const Color(0xFF9B8CFF);
    }
  }

  Color get secondaryColor {
    switch (creatureId) {
      // Kaelen - Bright Scarlet Glow
      case 'eclipse_lost_souls_001':
        return const Color(0xFFFF5252);

      // Nerissa - Bright Aqua Glow
      case 'eclipse_lost_souls_002':
        return const Color(0xFFB8FFFF);

      // Orvath - Emerald Green Glow
      case 'eclipse_lost_souls_003':
        return const Color(0xFF76FF7A);

      default:
        return const Color(0xFFE2D8FF);
    }
  }

  @override
  State<EclipseAnimatedArtwork> createState() => _EclipseAnimatedArtworkState();
}

class _EclipseAnimatedArtworkState extends State<EclipseAnimatedArtwork>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value;
        final wave = math.sin(progress * math.pi * 2);
        final pulse = (wave + 1) / 2;
        final secondaryPulse = (math.sin(progress * math.pi * 4 + 0.8) + 1) / 2;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Powerful mystical aura.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.85 + pulse * 0.15,
                  colors: [
                    widget.secondaryColor.withValues(
                      alpha: 0.22 + pulse * 0.22,
                    ),
                    widget.primaryColor.withValues(alpha: 0.18 + pulse * 0.18),
                    widget.primaryColor.withValues(alpha: 0.08 + pulse * 0.12),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.35, 0.65, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.primaryColor.withValues(
                      alpha: 0.18 + pulse * 0.25,
                    ),
                    blurRadius: 30 + pulse * 25,
                    spreadRadius: 5 + pulse * 8,
                  ),
                  BoxShadow(
                    color: widget.secondaryColor.withValues(
                      alpha: 0.10 + secondaryPulse * 0.18,
                    ),
                    blurRadius: 45,
                    spreadRadius: 3 + secondaryPulse * 6,
                  ),
                ],
              ),
            ),

            // Magical energy rings.
            CustomPaint(
              painter: _EclipseRingPainter(
                progress,
                widget.primaryColor,
                widget.secondaryColor,
              ),
            ),

            // Floating creature artwork.
            Transform.translate(
              offset: Offset(math.sin(progress * math.pi * 2) * 5, wave * 8),
              child: Transform.rotate(
                angle: wave * 0.018,
                child: Transform.scale(
                  scale: 1.0 + pulse * 0.035,
                  child: Image.asset(
                    widget.imagePath,
                    fit: widget.fit,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.pets,
                          size: 65,
                          color: Colors.white38,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // Moving spirit particles.
            CustomPaint(
              painter: _EclipseParticlePainter(
                progress,
                widget.primaryColor,
                widget.secondaryColor,
              ),
            ),

            // Rotating mystical light.
            IgnorePointer(
              child: Opacity(
                opacity: 0.18 + pulse * 0.22,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: SweepGradient(
                      startAngle: progress * math.pi * 2,
                      endAngle: progress * math.pi * 2 + math.pi * 1.5,
                      colors: [
                        Colors.transparent,
                        widget.secondaryColor.withValues(alpha: 0.25),
                        widget.primaryColor.withValues(alpha: 0.55),
                        Colors.transparent,
                        widget.secondaryColor.withValues(alpha: 0.25),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.2, 0.3, 0.5, 0.7, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EclipseRingPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color secondaryColor;

  _EclipseRingPainter(this.progress, this.primaryColor, this.secondaryColor);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.38;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Outer orbit.
    canvas.save();
    canvas.rotate(progress * math.pi * 2);

    final outerPaint = Paint()
      ..color = primaryColor.withValues(
        alpha: 0.30 + (math.sin(progress * math.pi * 2) + 1) * 0.15,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    final outerRect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 2.1,
      height: radius * 1.35,
    );

    canvas.drawOval(outerRect, outerPaint);

    // Bright energy arc.
    final arcPaint = Paint()
      ..color = secondaryColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    canvas.drawArc(outerRect, 0, math.pi * 0.65, false, arcPaint);

    canvas.restore();

    // Inner orbit moving in reverse.
    canvas.save();
    canvas.rotate(-progress * math.pi * 2 * 1.4);

    final innerPaint = Paint()
      ..color = secondaryColor.withValues(alpha: 0.40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 1.6,
        height: radius * 1.8,
      ),
      innerPaint,
    );

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EclipseRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}

class _EclipseParticlePainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color secondaryColor;

  _EclipseParticlePainter(
    this.progress,
    this.primaryColor,
    this.secondaryColor,
  );

  static const List<Offset> _particles = [
    Offset(0.12, 0.78),
    Offset(0.22, 0.48),
    Offset(0.34, 0.86),
    Offset(0.44, 0.28),
    Offset(0.56, 0.68),
    Offset(0.68, 0.40),
    Offset(0.78, 0.82),
    Offset(0.88, 0.55),
    Offset(0.18, 0.20),
    Offset(0.82, 0.18),
    Offset(0.50, 0.12),
    Offset(0.92, 0.90),
    Offset(0.08, 0.40),
    Offset(0.30, 0.10),
    Offset(0.65, 0.90),
    Offset(0.95, 0.30),
    Offset(0.40, 0.75),
    Offset(0.72, 0.15),
    Offset(0.25, 0.60),
    Offset(0.55, 0.35),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < _particles.length; i++) {
      final particle = _particles[i];
      final phase = progress * math.pi * 2 + i * 1.7;

      final movement = math.sin(phase);
      final x = particle.dx * size.width + math.cos(phase * 0.7) * 8;
      final y = particle.dy * size.height - movement * 20;

      final opacity = (0.35 + (math.sin(phase) + 1) * 0.30).clamp(0.0, 0.95);

      final radius = 1.5 + (math.sin(phase) + 1) * 1.5;

      final color = i.isEven ? primaryColor : secondaryColor;

      final particlePaint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawCircle(Offset(x, y), radius, particlePaint);

      // Bright particle core.
      final corePaint = Paint()
        ..color = Colors.white.withValues(alpha: opacity * 0.8);

      canvas.drawCircle(Offset(x, y), radius * 0.35, corePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EclipseParticlePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}
