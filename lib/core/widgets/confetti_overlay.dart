import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Lightweight confetti burst with no external dependency — plays once
/// then disposes itself. Used when a day is completed.
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key, this.particleCount = 60});

  final int particleCount;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final random = Random();
    _particles = List.generate(
      widget.particleCount,
      (_) => _Particle.random(random),
    );
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2, milliseconds: 200),
    )..forward();
  }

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
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(_particles, _controller.value),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _Particle {
  _Particle({
    required this.x,
    required this.speed,
    required this.drift,
    required this.color,
    required this.size,
    required this.rotationSpeed,
    required this.startDelay,
  });

  final double x;
  final double speed;
  final double drift;
  final Color color;
  final double size;
  final double rotationSpeed;
  final double startDelay;

  factory _Particle.random(Random random) {
    return _Particle(
      x: random.nextDouble(),
      speed: 0.7 + random.nextDouble() * 0.6,
      drift: (random.nextDouble() - 0.5) * 0.4,
      color: AppColors.confettiColors[random.nextInt(
        AppColors.confettiColors.length,
      )],
      size: 5 + random.nextDouble() * 5,
      rotationSpeed: (random.nextDouble() - 0.5) * 10,
      startDelay: random.nextDouble() * 0.2,
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, this.progress);

  final List<_Particle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final t = ((progress - particle.startDelay) / (1 - particle.startDelay))
          .clamp(0.0, 1.0);
      if (t <= 0) continue;
      final dy = t * particle.speed * size.height * 1.1;
      final dx = particle.x * size.width + particle.drift * size.height * t;
      final opacity = (1 - t).clamp(0.0, 1.0);

      final paint = Paint()..color = particle.color.withValues(alpha: opacity);
      canvas.save();
      canvas.translate(dx, dy - size.height * 0.1);
      canvas.rotate(t * particle.rotationSpeed);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: particle.size,
          height: particle.size * 0.5,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
