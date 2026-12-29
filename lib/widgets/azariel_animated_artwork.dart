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
      duration: const Duration(seconds: 8),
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
          clipBehavior: Clip.none,
          children: [
            // Deep primordial aura behind Azariel.
            CustomPaint(painter: _AzarielPrimordialAuraPainter(progress)),

            // Eternal Core: primordial energy source.
            CustomPaint(painter: _AzarielEternalCorePainter(progress)),
            // Periodic primordial shockwave.
            CustomPaint(painter: _AzarielPrimordialShockwavePainter(progress)),
            // Ethereal wings behind Azariel.
            CustomPaint(painter: _AzarielEtherealWingsPainter(progress)),

            // Divine awakening halo.
            CustomPaint(painter: _AzarielAwakeningHaloPainter(progress)),

            // Divine vertical light beam.
            CustomPaint(painter: _AzarielAwakeningBeamPainter(progress)),
            // Expanding divine energy waves.
            CustomPaint(painter: _AzarielEnergyWavePainter(progress)),

            // Rotating magical energy circles.
            CustomPaint(painter: _AzarielEnergyRingPainter(progress)),

            // External divine energy arcs.
            CustomPaint(painter: _AzarielEnergyArcPainter(progress)),

            // Original golden atmosphere, enhanced.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(
                    math.sin(progress * math.pi * 2) * 0.08,
                    math.cos(progress * math.pi * 2) * 0.08,
                  ),
                  radius: 0.95 + pulse * 0.20,
                  colors: [
                    const Color(0xFFFFFBE6)
                        .withValues(alpha: 0.28 + pulse * 0.18),
                    const Color(0xFFFFE8A3)
                        .withValues(alpha: 0.20 + pulse * 0.16),
                    const Color(0xFFFFC247)
                        .withValues(alpha: 0.12 + pulse * 0.12),
                    const Color(0xFFFF9500)
                        .withValues(alpha: 0.05 + pulse * 0.08),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.25, 0.48, 0.72, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD166)
                        .withValues(alpha: 0.22 + pulse * 0.25),
                    blurRadius: 35 + pulse * 30,
                    spreadRadius: 7 + pulse * 10,
                  ),
                  BoxShadow(
                    color: const Color(0xFFFFA500)
                        .withValues(alpha: 0.12 + secondaryPulse * 0.20),
                    blurRadius: 55,
                    spreadRadius: 4 + secondaryPulse * 8,
                  ),
                ],
              ),
            ),

            // Character artwork with original floating motion.
            Padding(
              padding: const EdgeInsets.all(12),
              child: Transform.translate(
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
            ),

            // Divine energy flowing in front of the character.
            CustomPaint(painter: _AzarielFrontEnergyPainter(progress)),
            // Divine awakening flash.
            CustomPaint(painter: _AzarielAwakeningFlashPainter(progress)),
            // Original internal energy particles.
            CustomPaint(painter: _AzarielParticlePainter(progress)),

            // External particles escaping from the artwork.
            CustomPaint(painter: _AzarielExternalParticlePainter(progress)),

            // Periodic divine light flash.
            IgnorePointer(
              child: Opacity(
                opacity: 0.12 + pulse * 0.20,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: SweepGradient(
                      center: Alignment.center,
                      startAngle: progress * math.pi * 2,
                      endAngle: progress * math.pi * 2 + math.pi * 1.5,
                      colors: [
                        Colors.transparent,
                        const Color(0xFFFFE8A3).withValues(alpha: 0.20),
                        const Color(0xFFFFFBE6).withValues(alpha: 0.48),
                        Colors.transparent,
                        const Color(0xFFFFD166).withValues(alpha: 0.24),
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

// Massive golden aura expanding around Azariel.
class _AzarielPrimordialAuraPainter extends CustomPainter {
  final double progress;

  _AzarielPrimordialAuraPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final shortestSide = math.min(size.width, size.height);
    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;

    // Main aura.
    final auraRadius = shortestSide * (0.62 + pulse * 0.15);

    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFFBE6).withValues(alpha: 0.22),
          const Color(0xFFFFE8A3).withValues(alpha: 0.18 + pulse * 0.10),
          const Color(0xFFFFC247).withValues(alpha: 0.13 + pulse * 0.08),
          const Color(0xFFFF9500).withValues(alpha: 0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 0.25, 0.48, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: auraRadius));

    canvas.drawCircle(center, auraRadius, auraPaint);

    // Outer expanding aura layers.
    for (var i = 0; i < 3; i++) {
      final phase = (progress + i / 3) % 1.0;
      final radius = shortestSide * (0.42 + phase * 0.48);
      final opacity = (1.0 - phase) * (0.24 + pulse * 0.12);

      final glowPaint = Paint()
        ..color = const Color(0xFFFFD166)
            .withValues(alpha: opacity.clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 + (1 - phase) * 3
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

      canvas.drawCircle(center, radius, glowPaint);
    }

    // Golden divine rays.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * math.pi * 2);

    for (var i = 0; i < 20; i++) {
      final angle = i * math.pi * 2 / 20;
      final innerRadius = shortestSide * 0.25;
      final outerRadius =
          shortestSide * (0.42 + math.sin(progress * math.pi * 4 + i) * 0.09);

      final start = Offset(
        math.cos(angle) * innerRadius,
        math.sin(angle) * innerRadius,
      );

      final end = Offset(
        math.cos(angle) * outerRadius,
        math.sin(angle) * outerRadius,
      );

      final rayPaint = Paint()
        ..color = const Color(0xFFFFE8A3).withValues(alpha: 0.08 + pulse * 0.13)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawLine(start, end, rayPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AzarielPrimordialAuraPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Expanding waves of divine energy.
class _AzarielEnergyWavePainter extends CustomPainter {
  final double progress;

  _AzarielEnergyWavePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final shortestSide = math.min(size.width, size.height);

    for (var i = 0; i < 4; i++) {
      final phase = (progress * 2 + i / 4) % 1.0;
      final radius = shortestSide * (0.18 + phase * 0.78);
      final opacity = (1.0 - phase) * 0.45;

      final wavePaint = Paint()
        ..color = const Color(0xFFFFF1A8)
            .withValues(alpha: opacity.clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 + (1.0 - phase) * 3.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawCircle(center, radius, wavePaint);
    }

    // Divine pulse flashes twice per loop.
    final burstProgress = (progress * 2) % 1.0;
    final burstRadius = shortestSide * (0.22 + burstProgress * 0.65);
    final burstOpacity = (1.0 - burstProgress) * 0.30;

    final burstPaint = Paint()
      ..color = const Color(0xFFFFFBE6)
          .withValues(alpha: burstOpacity.clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);

    canvas.drawCircle(center, burstRadius, burstPaint);
  }

  @override
  bool shouldRepaint(covariant _AzarielEnergyWavePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Original magical rings with enhanced glow.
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

    final outerRect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 2.1,
      height: radius * 1.35,
    );

    final glowPaint = Paint()
      ..color = const Color(
        0xFFFFD166,
      ).withValues(alpha: 0.24 + (math.sin(progress * math.pi * 2) + 1) * 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);

    canvas.drawOval(outerRect, glowPaint);

    final ringPaint = Paint()
      ..color = const Color(0xFFFFF1A8).withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawOval(outerRect, ringPaint);

    canvas.drawArc(outerRect, 0, math.pi * 0.65, false, ringPaint);

    canvas.restore();

    // Inner counter-rotating ring.
    canvas.save();
    canvas.rotate(-progress * math.pi * 2 * 1.4);

    final innerRect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 1.6,
      height: radius * 1.8,
    );

    final innerPaint = Paint()
      ..color = const Color(0xFFFFE8A3).withValues(alpha: 0.40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawOval(innerRect, innerPaint);

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AzarielEnergyRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Floating golden arcs around the character.
class _AzarielEnergyArcPainter extends CustomPainter {
  final double progress;

  _AzarielEnergyArcPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.48;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    for (var i = 0; i < 6; i++) {
      final rotation = progress * math.pi * 2 * (i.isEven ? 1 : -1) + i * 0.9;

      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: radius * (1.5 + i * 0.10),
        height: radius * (1.0 + i * 0.08),
      );

      final arcPaint = Paint()
        ..color = const Color(
          0xFFFFD166,
        ).withValues(alpha: 0.24 + math.sin(progress * math.pi * 2 + i) * 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawArc(
        rect,
        rotation,
        math.pi * (0.30 + i * 0.04),
        false,
        arcPaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AzarielEnergyArcPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Golden energy flowing in front of Azariel.
class _AzarielFrontEnergyPainter extends CustomPainter {
  final double progress;

  _AzarielFrontEnergyPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final shortestSide = math.min(size.width, size.height);
    final center = Offset(size.width / 2, size.height / 2);

    canvas.save();
    canvas.translate(center.dx, center.dy);

    for (var i = 0; i < 8; i++) {
      final angle = progress * math.pi * 2 + i * math.pi / 4;
      final radius =
          shortestSide * (0.20 + math.sin(progress * math.pi * 4 + i) * 0.10);

      final start = Offset(math.cos(angle) * radius, math.sin(angle) * radius);

      final end = Offset(
        math.cos(angle + 0.45) * radius * 1.6,
        math.sin(angle + 0.45) * radius * 1.6,
      );

      final energyPaint = Paint()
        ..color = const Color(0xFFFFE8A3).withValues(
          alpha: 0.18 + math.sin(progress * math.pi * 2 + i).abs() * 0.24,
        )
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

      canvas.drawLine(start, end, energyPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AzarielFrontEnergyPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Original golden energy particles.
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

      final particleRadius = 1.5 + (math.sin(phase) + 1) * 1.5;

      final paint = Paint()
        ..color = const Color(0xFFFFE8A3).withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawCircle(Offset(x, y), particleRadius, paint);

      final corePaint = Paint()
        ..color = Colors.white.withValues(alpha: opacity * 0.8);

      canvas.drawCircle(Offset(x, y), particleRadius * 0.35, corePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AzarielParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// External radiant particles moving away from Azariel.
class _AzarielExternalParticlePainter extends CustomPainter {
  final double progress;

  _AzarielExternalParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final shortestSide = math.min(size.width, size.height);

    for (var i = 0; i < 36; i++) {
      final phase = (progress + i / 36) % 1.0;
      final angle =
          i * math.pi * 2 / 36 + math.sin(progress * math.pi * 4 + i) * 0.12;

      final distance = shortestSide * (0.22 + phase * 0.58);

      final position = Offset(
        center.dx + math.cos(angle) * distance,
        center.dy + math.sin(angle) * distance,
      );

      final opacity = (1.0 - phase) * 0.90;

      final particleRadius = 1.8 + math.sin(phase * math.pi).abs() * 3.0;

      final glowPaint = Paint()
        ..color = const Color(0xFFFFE8A3)
            .withValues(alpha: opacity.clamp(0.0, 1.0))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

      canvas.drawCircle(position, particleRadius, glowPaint);

      final corePaint = Paint()
        ..color = Colors.white.withValues(alpha: opacity.clamp(0.0, 1.0));

      canvas.drawCircle(position, particleRadius * 0.35, corePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AzarielExternalParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _AzarielAwakeningHaloPainter extends CustomPainter {
  final double progress;

  _AzarielAwakeningHaloPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.43);
    final radius = math.min(size.width, size.height) * 0.40;
    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * math.pi * 0.35);

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 2.1,
      height: radius * 1.55,
    );

    final glowPaint = Paint()
      ..color = const Color(0xFFFFD166).withValues(alpha: 0.22 + pulse * 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);

    canvas.drawOval(rect, glowPaint);

    final haloPaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          Color(0xFFFFB52E),
          Color(0xFFFFFBE6),
          Color(0xFFFFD166),
          Color(0xFFFFFFFF),
          Color(0xFFFFB52E),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    canvas.drawOval(rect, haloPaint);

    final innerPaint = Paint()
      ..color = const Color(0xFFFFFBE6).withValues(alpha: 0.60 + pulse * 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 1.85,
        height: radius * 1.35,
      ),
      innerPaint,
    );

    // Awakening runes.
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi * 2 / 12;
      final runeRadius = radius * 0.95;

      final runeCenter = Offset(
        math.cos(angle) * runeRadius,
        math.sin(angle) * runeRadius * 0.72,
      );

      canvas.save();
      canvas.translate(runeCenter.dx, runeCenter.dy);
      canvas.rotate(angle);

      final runePaint = Paint()
        ..color = const Color(0xFFFFF1A8).withValues(alpha: 0.50 + pulse * 0.35)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

      canvas.drawLine(const Offset(-5, -7), const Offset(5, 7), runePaint);

      canvas.drawLine(const Offset(5, -7), const Offset(-5, 7), runePaint);

      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AzarielAwakeningHaloPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _AzarielAwakeningBeamPainter extends CustomPainter {
  final double progress;

  _AzarielAwakeningBeamPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = (math.sin(progress * math.pi * 4) + 1) / 2;
    final centerX = size.width / 2;

    final beamRect = Rect.fromLTWH(
      centerX - size.width * 0.20,
      0,
      size.width * 0.40,
      size.height,
    );

    final beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFFFFBE6).withValues(alpha: 0.02),
          const Color(0xFFFFE8A3).withValues(alpha: 0.08 + pulse * 0.10),
          const Color(0xFFFFFFFF).withValues(alpha: 0.12 + pulse * 0.15),
          const Color(0xFFFFD166).withValues(alpha: 0.05),
          Colors.transparent,
        ],
        stops: const [0.0, 0.25, 0.48, 0.72, 1.0],
      ).createShader(beamRect);

    canvas.drawRect(beamRect, beamPaint);

    final corePaint = Paint()
      ..color = const Color(0xFFFFFBE6).withValues(alpha: 0.10 + pulse * 0.15)
      ..strokeWidth = 2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawLine(
      Offset(centerX, 0),
      Offset(centerX, size.height),
      corePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AzarielAwakeningBeamPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _AzarielAwakeningFlashPainter extends CustomPainter {
  final double progress;

  _AzarielAwakeningFlashPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.43);
    final shortestSide = math.min(size.width, size.height);

    // Periodic awakening flash.
    final phase = (progress * 3) % 1.0;
    final flashIntensity = math
        .pow((1.0 - phase).clamp(0.0, 1.0), 3)
        .toDouble();

    final flashPaint = Paint()
      ..color = const Color(0xFFFFFBE6).withValues(alpha: flashIntensity * 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);

    canvas.drawCircle(center, shortestSide * (0.12 + phase * 0.48), flashPaint);

    // White-gold divine rays.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * math.pi * 2);

    for (var i = 0; i < 16; i++) {
      final angle = i * math.pi * 2 / 16;
      final rayLength = shortestSide * (0.28 + flashIntensity * 0.25);

      final start = Offset(
        math.cos(angle) * shortestSide * 0.12,
        math.sin(angle) * shortestSide * 0.12,
      );

      final end = Offset(
        math.cos(angle) * rayLength,
        math.sin(angle) * rayLength,
      );

      final rayPaint = Paint()
        ..color = const Color(0xFFFFFBE6)
            .withValues(alpha: flashIntensity * 0.65)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);

      canvas.drawLine(start, end, rayPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AzarielAwakeningFlashPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _AzarielEtherealWingsPainter extends CustomPainter {
  final double progress;

  _AzarielEtherealWingsPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.46);
    final wingSpan = size.width * 0.43;

    // Wings slowly open and close.
    final opening = (math.sin(progress * math.pi * 2) + 1) / 2;

    final opacity = 0.18 + opening * 0.25;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    for (var side = -1; side <= 1; side += 2) {
      final wingPath = Path();

      wingPath.moveTo(0, 0);

      wingPath.cubicTo(
        side * wingSpan * 0.25,
        -size.height * 0.32,
        side * wingSpan * 0.85,
        -size.height * 0.38,
        side * wingSpan,
        -size.height * 0.12,
      );

      wingPath.cubicTo(
        side * wingSpan * 0.82,
        size.height * 0.08,
        side * wingSpan * 0.38,
        size.height * 0.18,
        0,
        size.height * 0.08,
      );

      wingPath.close();

      final wingPaint = Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFFFFFBE6).withValues(alpha: opacity),
                const Color(0xFFFFD166).withValues(alpha: opacity * 0.65),
                const Color(0xFFFFB52E).withValues(alpha: opacity * 0.18),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromLTRB(
                -wingSpan,
                -size.height * 0.4,
                wingSpan,
                size.height * 0.25,
              ),
            );

      canvas.drawPath(wingPath, wingPaint);

      final outlinePaint = Paint()
        ..color = const Color(0xFFFFF1A8).withValues(alpha: opacity * 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);

      canvas.drawPath(wingPath, outlinePaint);

      // Individual feather-like energy streaks.
      for (var i = 0; i < 9; i++) {
        final t = i / 9;

        final start = Offset(side * wingSpan * 0.08, size.height * 0.03);

        final end = Offset(
          side * wingSpan * (0.25 + t * 0.75),
          -size.height * (0.08 + t * 0.25),
        );

        final featherPaint = Paint()
          ..color = const Color(0xFFFFFBE6)
              .withValues(alpha: opacity * (1 - t) * 0.8)
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

        canvas.drawLine(start, end, featherPaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AzarielEtherealWingsPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _AzarielEternalCorePainter extends CustomPainter {
  final double progress;

  _AzarielEternalCorePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.46);
    final shortestSide = math.min(size.width, size.height);

    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;
    final secondaryPulse = (math.sin(progress * math.pi * 4 + 0.7) + 1) / 2;

    final coreRadius = shortestSide * (0.13 + pulse * 0.07);

    // Outer core glow.
    final outerGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFFFFF).withValues(alpha: 0.65 + pulse * 0.25),
          const Color(0xFFFFFBE6).withValues(alpha: 0.45 + pulse * 0.20),
          const Color(0xFFFFD166)
              .withValues(alpha: 0.25 + secondaryPulse * 0.20),
          const Color(0xFFFFA500).withValues(alpha: 0.10),
          Colors.transparent,
        ],
        stops: const [0.0, 0.18, 0.40, 0.68, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius * 3.8))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);

    canvas.drawCircle(center, coreRadius * 3.8, outerGlowPaint);

    // Inner radiant core.
    final corePaint = Paint()
      ..shader = const RadialGradient(
        colors: [
          Colors.white,
          Color(0xFFFFFBE6),
          Color(0xFFFFE8A3),
          Color(0xFFFFD166),
          Colors.transparent,
        ],
        stops: [0.0, 0.20, 0.42, 0.68, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius));

    canvas.drawCircle(center, coreRadius, corePaint);

    // Rotating core energy rings.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * math.pi * 2);

    for (var i = 0; i < 3; i++) {
      final ringRadius = coreRadius * (1.5 + i * 0.65);

      final ringRect = Rect.fromCenter(
        center: Offset.zero,
        width: ringRadius * 2.0,
        height: ringRadius * (1.35 + pulse * 0.15),
      );

      final ringPaint = Paint()
        ..color = const Color(0xFFFFF1A8).withValues(alpha: 0.45 + pulse * 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 + pulse * 1.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

      canvas.drawArc(
        ringRect,
        i * math.pi / 2,
        math.pi * 1.25,
        false,
        ringPaint,
      );
    }

    canvas.restore();

    // Core energy bursts radiating outward.
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 + progress * math.pi * 2;

      final rayLength = coreRadius * (2.2 + secondaryPulse * 1.6);

      final start = Offset(
        center.dx + math.cos(angle) * coreRadius * 0.65,
        center.dy + math.sin(angle) * coreRadius * 0.65,
      );

      final end = Offset(
        center.dx + math.cos(angle) * rayLength,
        center.dy + math.sin(angle) * rayLength,
      );

      final rayPaint = Paint()
        ..color = const Color(0xFFFFFBE6).withValues(alpha: 0.15 + pulse * 0.35)
        ..strokeWidth = 2.0 + pulse * 2
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawLine(start, end, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AzarielEternalCorePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _AzarielPrimordialShockwavePainter extends CustomPainter {
  final double progress;

  _AzarielPrimordialShockwavePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.46);

    // Two expanding shockwaves per animation cycle.
    for (var i = 0; i < 2; i++) {
      final waveProgress = (progress * 2 + i * 0.5) % 1.0;

      final radius = size.shortestSide * (0.12 + waveProgress * 0.62);

      final opacity = (1.0 - waveProgress) * 0.48;


      final paint = Paint()
        ..color = const Color(0xFFFFF1B0).withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0 * (1.0 - waveProgress) + 0.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

      canvas.drawCircle(center, radius, paint);

      // Subtle secondary energy ripple.
      final innerPaint = Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: opacity * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;

      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: radius * 2.0,
          height: radius * 1.35,
        ),
        innerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AzarielPrimordialShockwavePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
