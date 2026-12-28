import 'dart:math' as math;

import 'package:flutter/material.dart';

class SylvariaAnimatedArtwork extends StatefulWidget {
  final String imagePath;
  final BoxFit fit;

  const SylvariaAnimatedArtwork({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
  });

  static const Color primaryColor = Color(0xFF168B45);
  static const Color secondaryColor = Color(0xFF76FFB0);
  static const Color goldenColor = Color(0xFFFFD76A);

  @override
  State<SylvariaAnimatedArtwork> createState() =>
      _SylvariaAnimatedArtworkState();
}

class _SylvariaAnimatedArtworkState extends State<SylvariaAnimatedArtwork>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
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
            // Primordial life aura.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.85 + pulse * 0.15,
                  colors: [
                    SylvariaAnimatedArtwork.secondaryColor.withValues(
                      alpha: 0.16 + pulse * 0.20,
                    ),
                    SylvariaAnimatedArtwork.primaryColor.withValues(
                      alpha: 0.15 + pulse * 0.15,
                    ),
                    SylvariaAnimatedArtwork.goldenColor.withValues(
                      alpha: 0.06 + secondaryPulse * 0.12,
                    ),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.35, 0.68, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: SylvariaAnimatedArtwork.primaryColor.withValues(
                      alpha: 0.18 + pulse * 0.20,
                    ),
                    blurRadius: 35 + pulse * 20,
                    spreadRadius: 5 + pulse * 8,
                  ),
                  BoxShadow(
                    color: SylvariaAnimatedArtwork.goldenColor.withValues(
                      alpha: 0.08 + secondaryPulse * 0.15,
                    ),
                    blurRadius: 45,
                    spreadRadius: 3 + secondaryPulse * 6,
                  ),
                ],
              ),
            ),

            // Rotating nature magic circles.
            CustomPaint(painter: _SylvariaRingPainter(progress)),

            // Floating goddess artwork.
            Transform.translate(
              offset: Offset(math.sin(progress * math.pi * 2) * 3.5, wave * 6),
              child: Transform.rotate(
                angle: wave * 0.008,
                child: Transform.scale(
                  scale: 1.0 + pulse * 0.018,
                  child: Image.asset(
                    widget.imagePath,
                    fit: widget.fit,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.local_florist,
                          size: 65,
                          color: Colors.white38,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // Floating life particles and leaves.
            CustomPaint(painter: _SylvariaParticlePainter(progress)),

            // Flowing golden-green primordial light.
            IgnorePointer(
              child: Opacity(
                opacity: 0.10 + pulse * 0.15,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: SweepGradient(
                      startAngle: progress * math.pi * 2,
                      endAngle: progress * math.pi * 2 + math.pi * 1.5,
                      colors: [
                        Colors.transparent,
                        SylvariaAnimatedArtwork.secondaryColor.withValues(
                          alpha: 0.20,
                        ),
                        SylvariaAnimatedArtwork.goldenColor.withValues(
                          alpha: 0.45,
                        ),
                        Colors.transparent,
                        SylvariaAnimatedArtwork.primaryColor.withValues(
                          alpha: 0.35,
                        ),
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

class _SylvariaRingPainter extends CustomPainter {
  final double progress;

  _SylvariaRingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.38;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Outer emerald life circle.
    canvas.save();
    canvas.rotate(progress * math.pi * 2 * 0.45);

    final outerPaint = Paint()
      ..color = SylvariaAnimatedArtwork.primaryColor.withValues(
        alpha: 0.28 + (math.sin(progress * math.pi * 2) + 1) * 0.12,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    final outerRect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 2.1,
      height: radius * 1.45,
    );

    canvas.drawOval(outerRect, outerPaint);

    // Golden life energy arc.
    final arcPaint = Paint()
      ..color = SylvariaAnimatedArtwork.goldenColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    canvas.drawArc(
      outerRect,
      progress * math.pi * 2,
      math.pi * 0.55,
      false,
      arcPaint,
    );

    canvas.restore();

    // Inner reverse rotating circle.
    canvas.save();
    canvas.rotate(-progress * math.pi * 2 * 0.7);

    final innerPaint = Paint()
      ..color = SylvariaAnimatedArtwork.secondaryColor.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final innerRect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 1.55,
      height: radius * 1.85,
    );

    canvas.drawOval(innerRect, innerPaint);

    // Small magical nature symbols along the orbit.
    final symbolPaint = Paint()
      ..color = SylvariaAnimatedArtwork.goldenColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      final point = Offset(
        math.cos(angle) * radius * 0.85,
        math.sin(angle) * radius * 0.85,
      );

      canvas.drawCircle(point, 3.5, symbolPaint);
    }

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SylvariaRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _SylvariaParticlePainter extends CustomPainter {
  final double progress;

  _SylvariaParticlePainter(this.progress);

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
      final x = particle.dx * size.width + math.cos(phase * 0.7) * 9;
      final y = particle.dy * size.height - movement * 24;

      final opacity = (0.25 + (math.sin(phase) + 1) * 0.30).clamp(0.0, 0.85);

      final radius = 1.5 + (math.sin(phase) + 1) * 1.3;

      final color = i.isEven
          ? SylvariaAnimatedArtwork.secondaryColor
          : SylvariaAnimatedArtwork.goldenColor;

      final particlePaint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);

      canvas.drawCircle(Offset(x, y), radius, particlePaint);

      final corePaint = Paint()
        ..color = Colors.white.withValues(alpha: opacity * 0.75);

      canvas.drawCircle(Offset(x, y), radius * 0.35, corePaint);

      // Small floating leaf-shaped particles.
      if (i % 3 == 0) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(phase * 0.4);

        final leafPaint = Paint()
          ..color = SylvariaAnimatedArtwork.primaryColor.withValues(
            alpha: opacity * 0.8,
          )
          ..style = PaintingStyle.fill;

        final leafPath = Path()
          ..moveTo(0, -radius * 1.8)
          ..quadraticBezierTo(radius * 1.8, -radius * 0.8, 0, radius * 1.8)
          ..quadraticBezierTo(-radius * 1.8, -radius * 0.8, 0, -radius * 1.8);

        canvas.drawPath(leafPath, leafPaint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SylvariaParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
