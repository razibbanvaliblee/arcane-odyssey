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
      duration: const Duration(seconds: 5),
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
        final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Golden aura.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFE8A3)
                        .withValues(alpha: 0.10 + pulse * 0.12),
                    const Color(0xFFFFD166)
                        .withValues(alpha: 0.04 + pulse * 0.05),
                    Colors.transparent,
                  ],
                  stops: const [0.1, 0.55, 1],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD166)
                        .withValues(alpha: 0.08 + pulse * 0.13),
                    blurRadius: 18 + pulse * 12,
                    spreadRadius: 1 + pulse * 3,
                  ),
                ],
              ),
            ),

            // Gentle floating movement.
            Transform.translate(
              offset: Offset(0, math.sin(progress * math.pi * 2) * 2.5),
              child: Transform.scale(
                scale: 1 + pulse * 0.012,
                child: Image.asset(
                  widget.imagePath,
                  fit: widget.fit,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(Icons.pets, size: 65, color: Colors.white38),
                    );
                  },
                ),
              ),
            ),

            // Floating golden particles.
            CustomPaint(painter: _AzarielParticlePainter(progress)),
          ],
        );
      },
    );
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
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < _particles.length; i++) {
      final particle = _particles[i];

      final phase = progress * math.pi * 2 + i * 1.7;
      final movement = math.sin(phase);

      final x = particle.dx * size.width + math.cos(phase * 0.7) * 4;

      final y = particle.dy * size.height + movement * 12;

      final opacity = (0.25 + (math.sin(phase) + 1) * 0.3).clamp(0.0, 0.85);

      final radius = 1.2 + (math.sin(phase) + 1) * 0.9;

      final paint = Paint()
        ..color = const Color(0xFFFFE8A3).withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AzarielParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
