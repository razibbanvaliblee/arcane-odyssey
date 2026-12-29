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
            // 1. Primordial life aura.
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

            // 2. Divine background halo.
            CustomPaint(painter: _SylvariaDivineHaloPainter(progress)),

            // 3. Primordial wings.
            CustomPaint(painter: _SylvariaPrimordialWingsPainter(progress)),

            // 4. Nature magic circles.
            CustomPaint(painter: _SylvariaRingPainter(progress)),

            // 5. Primordial light beam.
            CustomPaint(painter: _SylvariaLightBeamPainter(progress)),

            // 6. Floating ancient runes.
            CustomPaint(painter: _SylvariaAncientRunesPainter(progress)),

            // 7. Shockwaves.
            CustomPaint(painter: _SylvariaShockwavePainter(progress)),

            // 8. Main Sylvaria artwork.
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

            // 9. Eternal life core.
            CustomPaint(painter: _SylvariaEternalCorePainter(progress)),

            // 10. Floating life particles.
            CustomPaint(painter: _SylvariaParticlePainter(progress)),

            // 11. Divine leaf storm.
            CustomPaint(painter: _SylvariaLeafStormPainter(progress)),

            // 12. Nature awakening flash.
            CustomPaint(painter: _SylvariaAwakeningFlashPainter(progress)),

            // 13. Flowing golden-green light.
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

class _SylvariaDivineHaloPainter extends CustomPainter {
  final double progress;

  _SylvariaDivineHaloPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.28);
    final radius = math.min(size.width, size.height) * 0.19;
    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * math.pi * 2 * 0.18);

    final glowPaint = Paint()
      ..color = SylvariaAnimatedArtwork.goldenColor.withValues(
        alpha: 0.12 + pulse * 0.12,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

    final haloRect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 2.5,
      height: radius * 0.85,
    );

    canvas.drawOval(haloRect, glowPaint);

    final haloPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF168B45),
          Color(0xFF76FFB0),
          Color(0xFFFFD76A),
          Color(0xFF168B45),
        ],
      ).createShader(haloRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    canvas.drawOval(haloRect, haloPaint);

    final runePaint = Paint()
      ..color = SylvariaAnimatedArtwork.goldenColor.withValues(alpha: 0.8)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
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
  bool shouldRepaint(covariant _SylvariaDivineHaloPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _SylvariaPrimordialWingsPainter extends CustomPainter {
  final double progress;

  _SylvariaPrimordialWingsPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height * 0.43;
    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;
    final opening = 0.88 + pulse * 0.12;

    for (var side = -1; side <= 1; side += 2) {
      final direction = side.toDouble();
      final origin = Offset(size.width * 0.5, centerY);

      final path = Path()
        ..moveTo(origin.dx, origin.dy)
        ..cubicTo(
          origin.dx + direction * size.width * 0.12,
          origin.dy - size.height * 0.17,
          origin.dx + direction * size.width * 0.31 * opening,
          origin.dy - size.height * 0.27,
          origin.dx + direction * size.width * 0.40 * opening,
          origin.dy - size.height * 0.04,
        )
        ..cubicTo(
          origin.dx + direction * size.width * 0.29,
          origin.dy + size.height * 0.05,
          origin.dx + direction * size.width * 0.15,
          origin.dy + size.height * 0.12,
          origin.dx,
          origin.dy,
        )
        ..close();

      final wingPaint = Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                SylvariaAnimatedArtwork.secondaryColor.withValues(alpha: 0.25),
                SylvariaAnimatedArtwork.primaryColor.withValues(alpha: 0.12),
                SylvariaAnimatedArtwork.goldenColor.withValues(alpha: 0.05),
              ],
            ).createShader(
              Rect.fromLTWH(
                0,
                centerY - size.height * 0.3,
                size.width,
                size.height * 0.5,
              ),
            );

      canvas.drawPath(path, wingPaint);

      final outlinePaint = Paint()
        ..color = SylvariaAnimatedArtwork.secondaryColor.withValues(
          alpha: 0.35 + pulse * 0.25,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawPath(path, outlinePaint);

      for (var i = 0; i < 8; i++) {
        final t = i / 7;
        final x =
            origin.dx + direction * size.width * (0.09 + t * 0.30) * opening;
        final y = centerY - size.height * (0.08 + math.sin(t * math.pi) * 0.13);

        final featherPaint = Paint()
          ..color = i.isEven
              ? SylvariaAnimatedArtwork.goldenColor.withValues(alpha: 0.42)
              : SylvariaAnimatedArtwork.secondaryColor.withValues(alpha: 0.48)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;

        canvas.drawLine(
          Offset(origin.dx + direction * size.width * 0.04, centerY),
          Offset(x, y),
          featherPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SylvariaPrimordialWingsPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _SylvariaEternalCorePainter extends CustomPainter {
  final double progress;

  _SylvariaEternalCorePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.53);

    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;
    final secondaryPulse = (math.sin(progress * math.pi * 4 + 0.8) + 1) / 2;

    final radius =
        size.shortestSide * (0.052 + pulse * 0.010 + secondaryPulse * 0.004);

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.55 + pulse * 0.2),
          SylvariaAnimatedArtwork.secondaryColor.withValues(alpha: 0.25),
          SylvariaAnimatedArtwork.primaryColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 3.5));

    canvas.drawCircle(center, radius * 3.5, glowPaint);

    final corePaint = Paint()
      ..shader = const RadialGradient(
        colors: [Colors.white, Color(0xFF76FFB0), Color(0xFF168B45)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, corePaint);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-progress * math.pi * 2 * 0.65);

    final ringPaint = Paint()
      ..color = SylvariaAnimatedArtwork.goldenColor.withValues(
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
  bool shouldRepaint(covariant _SylvariaEternalCorePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _SylvariaShockwavePainter extends CustomPainter {
  final double progress;

  _SylvariaShockwavePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.55);

    final baseRadius = size.shortestSide * 0.12;

    for (var i = 0; i < 2; i++) {
      final phase = (progress + i * 0.5) % 1.0;
      final radius = baseRadius + phase * size.shortestSide * 0.38;
      final opacity = (1.0 - phase) * 0.32;

      final shockwavePaint = Paint()
        ..color = SylvariaAnimatedArtwork.secondaryColor.withValues(
          alpha: opacity,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * (1.0 - phase) + 0.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: radius * 2.0,
          height: radius * 1.15,
        ),
        shockwavePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SylvariaShockwavePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _SylvariaLightBeamPainter extends CustomPainter {
  final double progress;

  _SylvariaLightBeamPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = (math.sin(progress * math.pi * 2) + 1) / 2;

    final beamPath = Path()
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

    final beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          SylvariaAnimatedArtwork.goldenColor.withValues(
            alpha: 0.02 + pulse * 0.07,
          ),
          SylvariaAnimatedArtwork.secondaryColor.withValues(
            alpha: 0.05 + pulse * 0.10,
          ),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(beamPath, beamPaint);

    final centerBeam = Paint()
      ..shader =
          LinearGradient(
            colors: [
              Colors.transparent,
              SylvariaAnimatedArtwork.goldenColor.withValues(
                alpha: 0.16 + pulse * 0.12,
              ),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromLTWH(
              size.width * 0.47,
              0,
              size.width * 0.06,
              size.height * 0.8,
            ),
          );

    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.47, 0, size.width * 0.06, size.height * 0.8),
      centerBeam,
    );
  }

  @override
  bool shouldRepaint(covariant _SylvariaLightBeamPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _SylvariaAncientRunesPainter extends CustomPainter {
  final double progress;

  _SylvariaAncientRunesPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.47);
    final orbitX = size.width * 0.39;
    final orbitY = size.height * 0.32;

    final runePaint = Paint()
      ..color = SylvariaAnimatedArtwork.goldenColor.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 8; i++) {
      final angle = progress * math.pi * 2 * 0.35 + i * math.pi / 4;

      final position = Offset(
        center.dx + math.cos(angle) * orbitX,
        center.dy + math.sin(angle) * orbitY,
      );

      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(angle + math.pi / 2);

      final runeSize = size.shortestSide * 0.018;

      final runePath = Path()
        ..moveTo(0, -runeSize)
        ..lineTo(runeSize * 0.7, 0)
        ..lineTo(0, runeSize)
        ..moveTo(-runeSize * 0.5, -runeSize * 0.35)
        ..lineTo(runeSize * 0.5, -runeSize * 0.35)
        ..moveTo(-runeSize * 0.5, runeSize * 0.35)
        ..lineTo(runeSize * 0.5, runeSize * 0.35);

      canvas.drawPath(runePath, runePaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SylvariaAncientRunesPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _SylvariaLeafStormPainter extends CustomPainter {
  final double progress;

  _SylvariaLeafStormPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 18; i++) {
      final phase = progress * math.pi * 2 + i * 2.1;
      final orbit = 0.24 + (i % 4) * 0.055;

      final x = size.width * 0.5 + math.cos(phase * 0.65) * size.width * orbit;

      final y = size.height * 0.5 + math.sin(phase) * size.height * 0.34;

      final leafSize =
          size.shortestSide * (0.009 + (math.sin(phase) + 1) * 0.003);

      final opacity = (0.18 + (math.sin(phase) + 1) * 0.16).clamp(0.0, 0.5);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(phase);

      final leafPaint = Paint()
        ..shader =
            LinearGradient(
              colors: [
                SylvariaAnimatedArtwork.secondaryColor.withValues(
                  alpha: opacity,
                ),
                SylvariaAnimatedArtwork.goldenColor.withValues(
                  alpha: opacity * 0.8,
                ),
              ],
            ).createShader(
              Rect.fromCenter(
                center: Offset.zero,
                width: leafSize * 3,
                height: leafSize * 2,
              ),
            );

      final leafPath = Path()
        ..moveTo(0, -leafSize * 2)
        ..quadraticBezierTo(leafSize * 2.5, -leafSize, 0, leafSize * 2)
        ..quadraticBezierTo(-leafSize * 2.5, -leafSize, 0, -leafSize * 2);

      canvas.drawPath(leafPath, leafPaint);

      final veinPaint = Paint()
        ..color = Colors.white.withValues(alpha: opacity * 0.65)
        ..strokeWidth = 0.7;

      canvas.drawLine(Offset.zero, Offset(0, leafSize * 1.5), veinPaint);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SylvariaLeafStormPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _SylvariaAwakeningFlashPainter extends CustomPainter {
  final double progress;

  _SylvariaAwakeningFlashPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final phase = (progress * 2) % 1.0;

    final flash = math.pow((1 - phase).clamp(0.0, 1.0), 5).toDouble();

    if (flash < 0.015) return;

    final center = Offset(size.width * 0.5, size.height * 0.48);

    final flashPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              Colors.white.withValues(alpha: flash * 0.22),
              SylvariaAnimatedArtwork.secondaryColor.withValues(
                alpha: flash * 0.16,
              ),
              SylvariaAnimatedArtwork.goldenColor.withValues(
                alpha: flash * 0.08,
              ),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(center: center, radius: size.shortestSide * 0.55),
          );

    canvas.drawRect(Offset.zero & size, flashPaint);

    final rayPaint = Paint()
      ..color = SylvariaAnimatedArtwork.goldenColor.withValues(
        alpha: flash * 0.32,
      )
      ..strokeWidth = 1.4;

    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;

      final start = Offset(
        center.dx + math.cos(angle) * size.shortestSide * 0.12,
        center.dy + math.sin(angle) * size.shortestSide * 0.12,
      );

      final end = Offset(
        center.dx + math.cos(angle) * size.shortestSide * 0.48,
        center.dy + math.sin(angle) * size.shortestSide * 0.48,
      );

      canvas.drawLine(start, end, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SylvariaAwakeningFlashPainter oldDelegate) {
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
