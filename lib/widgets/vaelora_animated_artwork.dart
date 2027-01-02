
import 'dart:math' as math;

import 'package:flutter/material.dart';

class VaeloraAnimatedArtwork extends StatefulWidget {
  final String imagePath;
  final BoxFit fit;

  const VaeloraAnimatedArtwork({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
  });

  static const Color primaryColor = Color(0xFF1769C2);
  static const Color secondaryColor = Color(0xFF75DFFF);
  static const Color iceColor = Color(0xFFDDF7FF);
  static const Color goldenColor = Color(0xFFFFDFA0);

  @override
  State<VaeloraAnimatedArtwork> createState() =>
      _VaeloraAnimatedArtworkState();
}

class _VaeloraAnimatedArtworkState extends State<VaeloraAnimatedArtwork>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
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
        final secondaryPulse =
            (math.sin(progress * math.pi * 4 + 0.8) + 1) / 2;

        return Stack(
          fit: StackFit.expand,
          children: [
            // 1. Eternal wind aura.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.85 + pulse * 0.15,
                  colors: [
                    VaeloraAnimatedArtwork.iceColor.withValues(
                      alpha: 0.17 + pulse * 0.18,
                    ),
                    VaeloraAnimatedArtwork.primaryColor.withValues(
                      alpha: 0.14 + pulse * 0.14,
                    ),
                    VaeloraAnimatedArtwork.goldenColor.withValues(
                      alpha: 0.05 + secondaryPulse * 0.10,
                    ),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.35, 0.68, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: VaeloraAnimatedArtwork.secondaryColor.withValues(
                      alpha: 0.16 + pulse * 0.20,
                    ),
                    blurRadius: 35 + pulse * 20,
                    spreadRadius: 5 + pulse * 8,
                  ),
                  BoxShadow(
                    color: VaeloraAnimatedArtwork.goldenColor.withValues(
                      alpha: 0.07 + secondaryPulse * 0.12,
                    ),
                    blurRadius: 45,
                    spreadRadius: 3 + secondaryPulse * 6,
                  ),
                ],
              ),
            ),

            // 2. Divine halo.
            CustomPaint(
              painter: _VaeloraHaloPainter(progress),
            ),

            // 3. Eternal wind vortex.
            CustomPaint(
              painter: _VaeloraWindVortexPainter(progress),
            ),

            // 4. Magical wind circles.
            CustomPaint(
              painter: _VaeloraRingPainter(progress),
            ),

            // 5. Primordial wind beams.
            CustomPaint(
              painter: _VaeloraLightBeamPainter(progress),
            ),

            // 6. Floating divine runes.
            CustomPaint(
              painter: _VaeloraRunesPainter(progress),
            ),

            // 7. Expanding wind shockwaves.
            CustomPaint(
              painter: _VaeloraShockwavePainter(progress),
            ),

            // 8. Main Vaelora artwork.
            Transform.translate(
              offset: Offset(
                math.sin(progress * math.pi * 2) * 3.0,
                wave * 5.0,
              ),
              child: Transform.rotate(
                angle: wave * 0.006,
                child: Transform.scale(
                  scale: 1.0 + pulse * 0.014,
                  child: Image.asset(
                    widget.imagePath,
                    fit: widget.fit,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.air,
                          size: 65,
                          color: Colors.white38,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // 9. Eternal wind core.
            CustomPaint(
              painter: _VaeloraEternalCorePainter(progress),
            ),

            // 10. Floating ice particles.
            CustomPaint(
              painter: _VaeloraParticlePainter(progress),
            ),

            // 11. Flowing wind ribbons.
            CustomPaint(
              painter: _VaeloraWindRibbonPainter(progress),
            ),

            // 12. Divine feather storm.
            CustomPaint(
              painter: _VaeloraFeatherPainter(progress),
            ),

            // 13. Eternal awakening flash.
            CustomPaint(
              painter: _VaeloraAwakeningFlashPainter(progress),
            ),

            // 14. Flowing celestial light.
            IgnorePointer(
              child: Opacity(
                opacity: 0.10 + pulse * 0.13,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: SweepGradient(
                      startAngle: progress * math.pi * 2,
                      endAngle: progress * math.pi * 2 + math.pi * 1.5,
                      colors: [
                        Colors.transparent,
                        VaeloraAnimatedArtwork.secondaryColor.withValues(
                          alpha: 0.22,
                        ),
                        VaeloraAnimatedArtwork.iceColor.withValues(
                          alpha: 0.42,
                        ),
                        Colors.transparent,
                        VaeloraAnimatedArtwork.primaryColor.withValues(
                          alpha: 0.30,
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

class _VaeloraHaloPainter extends CustomPainter {
  final double progress;

  _VaeloraHaloPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.28);
    final radius = math.min(size.width, size.height) * 0.19;
    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * math.pi * 2 * 0.12);

    final glowPaint = Paint()
      ..color = VaeloraAnimatedArtwork.secondaryColor.withValues(
        alpha: 0.13 + pulse * 0.14,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13);

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 2.5,
      height: radius * 0.85,
    );

    canvas.drawOval(rect, glowPaint);

    final haloPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF1769C2),
          Color(0xFF75DFFF),
          Color(0xFFFFDFA0),
          Color(0xFF1769C2),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3;

    canvas.drawOval(rect, haloPaint);

    final runePaint = Paint()
      ..color = VaeloraAnimatedArtwork.iceColor.withValues(alpha: 0.8)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;

      final inner = Offset(
        math.cos(angle) * radius * 1.08,
        math.sin(angle) * radius * 0.37,
      );

      final outer = Offset(
        math.cos(angle) * radius * 1.22,
        math.sin(angle) * radius * 0.43,
      );

      canvas.drawLine(inner, outer, runePaint);
      canvas.drawCircle(outer, 2.0 + pulse, runePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VaeloraHaloPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _VaeloraWindVortexPainter extends CustomPainter {
  final double progress;

  _VaeloraWindVortexPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.48);
    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;

    for (var side = -1; side <= 1; side += 2) {
      final direction = side.toDouble();

      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..cubicTo(
          center.dx + direction * size.width * 0.15,
          center.dy - size.height * 0.30,
          center.dx + direction * size.width * 0.48,
          center.dy - size.height * 0.24,
          center.dx + direction * size.width * 0.43,
          center.dy + size.height * 0.02,
        )
        ..cubicTo(
          center.dx + direction * size.width * 0.35,
          center.dy + size.height * 0.28,
          center.dx + direction * size.width * 0.12,
          center.dy + size.height * 0.26,
          center.dx,
          center.dy,
        );

      final paint = Paint()
        ..color = VaeloraAnimatedArtwork.secondaryColor.withValues(
          alpha: 0.16 + pulse * 0.13,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 + pulse * 3
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);

      canvas.drawPath(path, paint);

      final highlightPaint = Paint()
        ..color = VaeloraAnimatedArtwork.iceColor.withValues(
          alpha: 0.20 + pulse * 0.20,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(path, highlightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _VaeloraWindVortexPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _VaeloraRingPainter extends CustomPainter {
  final double progress;

  _VaeloraRingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) * 0.38;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(progress * math.pi * 2 * 0.35);

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 2.1,
      height: radius * 1.5,
    );

    final outerPaint = Paint()
      ..color = VaeloraAnimatedArtwork.secondaryColor.withValues(
        alpha: 0.25 + (math.sin(progress * math.pi * 2) + 1) * 0.10,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawOval(rect, outerPaint);

    final arcPaint = Paint()
      ..color = VaeloraAnimatedArtwork.goldenColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      progress * math.pi * 2,
      math.pi * 0.55,
      false,
      arcPaint,
    );

    canvas.restore();

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-progress * math.pi * 2 * 0.55);

    final innerPaint = Paint()
      ..color = VaeloraAnimatedArtwork.iceColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 1.55,
        height: radius * 1.85,
      ),
      innerPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VaeloraRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _VaeloraLightBeamPainter extends CustomPainter {
  final double progress;

  _VaeloraLightBeamPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;

    final beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          VaeloraAnimatedArtwork.iceColor.withValues(
            alpha: 0.02 + pulse * 0.07,
          ),
          VaeloraAnimatedArtwork.secondaryColor.withValues(
            alpha: 0.05 + pulse * 0.10,
          ),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);

    final path = Path()
      ..moveTo(size.width * 0.43, 0)
      ..lineTo(size.width * 0.57, 0)
      ..lineTo(size.width * 0.68, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.88,
        size.width * 0.32,
        size.height * 0.78,
      )
      ..close();

    canvas.drawPath(path, beamPaint);
  }

  @override
  bool shouldRepaint(covariant _VaeloraLightBeamPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _VaeloraRunesPainter extends CustomPainter {
  final double progress;

  _VaeloraRunesPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.47);

    final paint = Paint()
      ..color = VaeloraAnimatedArtwork.goldenColor.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 8; i++) {
      final angle = progress * math.pi * 2 * 0.3 + i * math.pi / 4;

      final position = Offset(
        center.dx + math.cos(angle) * size.width * 0.39,
        center.dy + math.sin(angle) * size.height * 0.32,
      );

      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(angle + math.pi / 2);

      final runeSize = size.shortestSide * 0.018;

      final path = Path()
        ..moveTo(0, -runeSize)
        ..lineTo(runeSize * 0.7, 0)
        ..lineTo(0, runeSize)
        ..moveTo(-runeSize * 0.5, -runeSize * 0.35)
        ..lineTo(runeSize * 0.5, -runeSize * 0.35)
        ..moveTo(-runeSize * 0.5, runeSize * 0.35)
        ..lineTo(runeSize * 0.5, runeSize * 0.35);

      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _VaeloraRunesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _VaeloraShockwavePainter extends CustomPainter {
  final double progress;

  _VaeloraShockwavePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.55);
    final baseRadius = size.shortestSide * 0.12;

    for (var i = 0; i < 2; i++) {
      final phase = (progress + i * 0.5) % 1.0;
      final radius = baseRadius + phase * size.shortestSide * 0.38;
      final opacity = (1.0 - phase) * 0.30;

      final paint = Paint()
        ..color = VaeloraAnimatedArtwork.secondaryColor.withValues(
          alpha: opacity,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * (1.0 - phase) + 0.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: radius * 2,
          height: radius * 1.15,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VaeloraShockwavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _VaeloraEternalCorePainter extends CustomPainter {
  final double progress;

  _VaeloraEternalCorePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.53);

    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;
    final radius = size.shortestSide * (0.045 + pulse * 0.009);

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.55 + pulse * 0.2),
          VaeloraAnimatedArtwork.secondaryColor.withValues(alpha: 0.25),
          VaeloraAnimatedArtwork.primaryColor.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(center: center, radius: radius * 3.5),
      );

    canvas.drawCircle(center, radius * 3.5, glowPaint);

    final corePaint = Paint()
      ..shader = const RadialGradient(
        colors: [
          Colors.white,
          Color(0xFF75DFFF),
          Color(0xFF1769C2),
        ],
      ).createShader(
        Rect.fromCircle(center: center, radius: radius),
      );

    canvas.drawCircle(center, radius, corePaint);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-progress * math.pi * 2 * 0.65);

    final ringPaint = Paint()
      ..color = VaeloraAnimatedArtwork.goldenColor.withValues(
        alpha: 0.45 + pulse * 0.25,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 4.2,
        height: radius * 1.6,
      ),
      ringPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VaeloraEternalCorePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _VaeloraWindRibbonPainter extends CustomPainter {
  final double progress;

  _VaeloraWindRibbonPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 5; i++) {
      final phase = progress * math.pi * 2 + i * math.pi * 0.4;
      final direction = i.isEven ? 1.0 : -1.0;

      final path = Path()
        ..moveTo(
          size.width * (direction > 0 ? 0.0 : 1.0),
          size.height * (0.25 + i * 0.12),
        )
        ..cubicTo(
          size.width * 0.25,
          size.height * (0.10 + math.sin(phase) * 0.12),
          size.width * 0.75,
          size.height * (0.85 + math.cos(phase) * 0.08),
          size.width * (direction > 0 ? 1.0 : 0.0),
          size.height * (0.35 + i * 0.08),
        );

      final paint = Paint()
        ..color = i.isEven
            ? VaeloraAnimatedArtwork.secondaryColor.withValues(alpha: 0.30)
            : VaeloraAnimatedArtwork.iceColor.withValues(alpha: 0.23)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 + (math.sin(phase) + 1) * 1.2
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _VaeloraWindRibbonPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _VaeloraFeatherPainter extends CustomPainter {
  final double progress;

  _VaeloraFeatherPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 14; i++) {
      final phase = progress * math.pi * 2 + i * 1.7;

      final x = size.width * (0.08 + (i % 7) * 0.14) +
          math.cos(phase) * 12;

      final y = size.height * (0.12 + (i % 5) * 0.18) +
          math.sin(phase * 0.8) * 22;

      final featherSize = size.shortestSide * 0.018;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(phase * 0.45);

      final paint = Paint()
        ..color = Colors.white.withValues(
          alpha: 0.28 + (math.sin(phase) + 1) * 0.16,
        )
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2);

      final path = Path()
        ..moveTo(0, -featherSize * 2)
        ..quadraticBezierTo(
          featherSize * 1.7,
          -featherSize * 0.5,
          0,
          featherSize * 2,
        )
        ..quadraticBezierTo(
          -featherSize * 1.7,
          -featherSize * 0.5,
          0,
          -featherSize * 2,
        );

      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _VaeloraFeatherPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _VaeloraAwakeningFlashPainter extends CustomPainter {
  final double progress;

  _VaeloraAwakeningFlashPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final phase = (progress * 2) % 1.0;
    final flash = math.pow(
      (1 - phase).clamp(0.0, 1.0),
      5,
    ).toDouble();

    if (flash < 0.015) return;

    final center = Offset(size.width * 0.5, size.height * 0.48);

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: flash * 0.22),
          VaeloraAnimatedArtwork.secondaryColor.withValues(
            alpha: flash * 0.16,
          ),
          VaeloraAnimatedArtwork.goldenColor.withValues(
            alpha: flash * 0.08,
          ),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: size.shortestSide * 0.55,
        ),
      );

    canvas.drawRect(Offset.zero & size, paint);

    final rayPaint = Paint()
      ..color = VaeloraAnimatedArtwork.iceColor.withValues(
        alpha: flash * 0.32,
      )
      ..strokeWidth = 1.4;

    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;

      canvas.drawLine(
        Offset(
          center.dx + math.cos(angle) * size.shortestSide * 0.12,
          center.dy + math.sin(angle) * size.shortestSide * 0.12,
        ),
        Offset(
          center.dx + math.cos(angle) * size.shortestSide * 0.48,
          center.dy + math.sin(angle) * size.shortestSide * 0.48,
        ),
        rayPaint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _VaeloraAwakeningFlashPainter oldDelegate,
  ) => oldDelegate.progress != progress;
}

class _VaeloraParticlePainter extends CustomPainter {
  final double progress;

  _VaeloraParticlePainter(this.progress);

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

      final x = particle.dx * size.width +
          math.cos(phase * 0.7) * 9;

      final y = particle.dy * size.height -
          math.sin(phase) * 24;

      final opacity = (0.25 + (math.sin(phase) + 1) * 0.30)
          .clamp(0.0, 0.85);

      final radius = 1.5 + (math.sin(phase) + 1) * 1.3;

      final color = i.isEven
          ? VaeloraAnimatedArtwork.secondaryColor
          : VaeloraAnimatedArtwork.iceColor;

      final particlePaint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          2.5,
        );

      canvas.drawCircle(Offset(x, y), radius, particlePaint);

      final corePaint = Paint()
        ..color = Colors.white.withValues(alpha: opacity * 0.75);

      canvas.drawCircle(
        Offset(x, y),
        radius * 0.35,
        corePaint,
      );

      if (i % 3 == 0) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(phase * 0.4);

        final windPaint = Paint()
          ..color = VaeloraAnimatedArtwork.secondaryColor.withValues(
            alpha: opacity * 0.75,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;

        final windPath = Path()
          ..moveTo(-radius * 2, radius)
          ..quadraticBezierTo(
            0,
            -radius * 2,
            radius * 2,
            -radius,
          );

        canvas.drawPath(windPath, windPaint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _VaeloraParticlePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
