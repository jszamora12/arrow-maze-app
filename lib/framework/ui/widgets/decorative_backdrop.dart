import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Fondo decorativo sutil para pantallas de resultado y estados vacíos:
/// un dot-grid tenue + un glow radial del color indicado. Evita las zonas
/// negras muertas sin competir con el contenido.
class DecorativeBackdrop extends StatelessWidget {
  final Color glowColor;

  const DecorativeBackdrop({super.key, required this.glowColor});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _BackdropPainter(glowColor: glowColor),
        size: Size.infinite,
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  final Color glowColor;

  _BackdropPainter({required this.glowColor});

  @override
  void paint(Canvas canvas, Size size) {
    // Glow radial suave en el tercio superior.
    final glowCenter = Offset(size.width / 2, size.height * 0.30);
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [glowColor.withValues(alpha: 0.16), Colors.transparent],
      ).createShader(
        Rect.fromCircle(center: glowCenter, radius: size.width * 0.55),
      );
    canvas.drawCircle(glowCenter, size.width * 0.55, glow);

    // Dot-grid tenue en todo el lienzo.
    final dot = Paint()..color = AppColors.dotGrid;
    const spacing = 34.0;
    for (var y = spacing / 2; y < size.height; y += spacing) {
      for (var x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.4, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) =>
      oldDelegate.glowColor != glowColor;
}

/// Lluvia de confeti animada para la celebración de victoria.
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key});

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..forward();

  late final List<_ConfettiParticle> _particles = List.generate(
    90,
    (i) => _ConfettiParticle(math.Random(i * 7 + 3)),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _ConfettiPainter(
            particles: _particles,
            progress: _controller.value,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _ConfettiParticle {
  final double x0;
  final double speed;
  final double drift;
  final double size;
  final double spin;
  final Color color;

  _ConfettiParticle(math.Random rnd)
      : x0 = rnd.nextDouble(),
        speed = 0.65 + rnd.nextDouble() * 0.75,
        drift = (rnd.nextDouble() - 0.5) * 0.35,
        size = 5 + rnd.nextDouble() * 6,
        spin = (rnd.nextDouble() - 0.5) * 14,
        color = AppColors
            .arrowPalette[rnd.nextInt(AppColors.arrowPalette.length)];
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final t = (progress * p.speed) % 1.0;
      // Cae desde arriba con una deriva lateral sinusoidal.
      final x =
          (p.x0 + p.drift * t + 0.04 * math.sin(t * 9 + p.spin)) * size.width;
      final y = t * (size.height + 60) - 30;
      // Se desvanece al final de la animación completa.
      final fade = (1.0 - progress).clamp(0.0, 1.0);
      paint.color = p.color.withValues(alpha: 0.9 * fade);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * p.spin);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero, width: p.size, height: p.size * 0.62),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
