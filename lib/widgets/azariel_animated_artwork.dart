import 'dart:math' as math;

import 'package:flutter/material.dart';

class AzarielAnimatedArtwork extends StatefulWidget {
  final String imagePath;
  final BoxFit fit;

  const AzarielAnimatedArtwork({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
  });

  @override
  State<AzarielAnimatedArtwork> createState() => _AzarielAnimatedArtworkState();
}

class _AzarielAnimatedArtworkState extends State<AzarielAnimatedArtwork>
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
            // Intense golden aura.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(
                    math.sin(progress * math.pi * 2) * 0.08,
                    math.cos(progress * math.pi * 2) * 0.08,
                  ),
                  radius: 0.85 + pulse * 0.15,
                  colors: [
                    const Color(0xFFFFF5C2)
                        .withValues(alpha: 0.20 + pulse * 0.20),
                    const Color(0xFFFFD166)
                        .withValues(alpha: 0.16 + pulse * 0.16),
                    const Color(0xFFFFA500)
                        .withValues(alpha: 0.07 + pulse * 0.10),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.35, 0.65, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD166)
                        .withValues(alpha: 0.18 + pulse * 0.24),
                    blurRadius: 30 + pulse * 25,
                    spreadRadius: 5 + pulse * 8,
                  ),
                  BoxShadow(
                    color: const Color(0xFFFFA500)
                        .withValues(alpha: 0.10 + secondaryPulse * 0.18),
                    blurRadius: 45,
                    spreadRadius: 3 + secondaryPulse * 6,
                  ),
                ],
              ),
            ),

            // Rotating magical energy rings.
            CustomPaint(painter: _AzarielEnergyRingPainter(progress)),

            // Moving character artwork.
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

            // Golden energy particles around the character.
            CustomPaint(painter: _AzarielParticlePainter(progress)),

            // Strong magical light waves.
            IgnorePointer(
              child: Opacity(
                opacity: 0.20 + pulse * 0.22,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: SweepGradient(
                      center: Alignment.center,
                      startAngle: progress * math.pi * 2,
                      endAngle: progress * math.pi * 2 + math.pi * 1.5,
                      colors: [
                        Colors.transparent,
                        const Color(0xFFFFE8A3).withValues(alpha: 0.25),
                        const Color(0xFFFFD166).withValues(alpha: 0.50),
                        Colors.transparent,
                        const Color(0xFFFFE8A3).withValues(alpha: 0.25),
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

class _AzarielEnergyRingPainter extends CustomPainter {
  final double progress;

  _AzarielEnergyRingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.38;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Outer rotating ring.
    canvas.save();
    canvas.rotate(progress * math.pi * 2);

    final outerRingPaint = Paint()
      ..color = const Color(
        0xFFFFD166,
      ).withValues(alpha: 0.25 + (math.sin(progress * math.pi * 2) + 1) * 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 2.1,
        height: radius * 1.35,
      ),
      outerRingPaint,
    );

    // Bright energy arc.
    final arcPaint = Paint()
      ..color = const Color(0xFFFFF1A8).withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 2.1,
        height: radius * 1.35,
      ),
      0,
      math.pi * 0.65,
      false,
      arcPaint,
    );

    canvas.restore();

    // Inner ring rotating in the opposite direction.
    canvas.save();
    canvas.rotate(-progress * math.pi * 2 * 1.4);

    final innerRingPaint = Paint()
      ..color = const Color(0xFFFFE8A3).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 1.6,
        height: radius * 1.8,
      ),
      innerRingPaint,
    );

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AzarielEnergyRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _AzarielParticlePainter extends CustomPainter {
  final double progress;

  _AzarielParticlePainter(this.progress);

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

      final paint = Paint()
        ..color = const Color(0xFFFFE8A3).withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawCircle(Offset(x, y), radius, paint);

      // Small bright core inside each particle.
      final corePaint = Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: opacity * 0.8);

      canvas.drawCircle(Offset(x, y), radius * 0.35, corePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AzarielParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
