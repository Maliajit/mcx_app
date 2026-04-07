import 'dart:math';
import 'package:flutter/material.dart';
import '../core/constants/colors.dart';

class _Particle {
  double baseX, baseY, r, vx, vy, opacity;
  bool isGold;
  _Particle({
    required this.baseX,
    required this.baseY,
    required this.r,
    required this.vx,
    required this.vy,
    required this.opacity,
    required this.isGold,
  });
}

class _ParticlePainter extends CustomPainter {
  final double animVal;
  final List<_Particle> particles;

  _ParticlePainter({required this.animVal, required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final dx = p.baseX + p.vx * animVal * 1000 % size.width;
      final dy = p.baseY + p.vy * animVal * 1000 % size.height;
      final cx = dx % size.width;
      final cy = dy % size.height;

      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            (p.isGold ? AppColors.gold : AppColors.silver)
                .withValues(alpha: p.opacity),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: p.r));

      canvas.drawCircle(Offset(cx, cy), p.r, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.animVal != animVal;
}



class ParticleBackground extends StatefulWidget {
  const ParticleBackground({super.key});

  @override
  State<ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<ParticleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Particle> _particles;
  final _rand = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();

    _particles = List.generate(20, (i) {
      return _Particle(
        baseX: _rand.nextDouble() * 400,
        baseY: _rand.nextDouble() * 900,
        r: _rand.nextDouble() * 40 + 15,
        vx: (_rand.nextDouble() - 0.5) * 0.3,
        vy: (_rand.nextDouble() - 0.5) * 0.3,
        opacity: _rand.nextDouble() * 0.15 + 0.05,
        isGold: _rand.nextDouble() > 0.4,
      );
    });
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
      builder: (_, child) => CustomPaint(
        painter: _ParticlePainter(
          animVal: _controller.value,
          particles: _particles,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
