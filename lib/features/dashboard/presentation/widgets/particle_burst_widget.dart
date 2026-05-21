import 'dart:math';
import 'package:flutter/material.dart';
import 'package:spend_arc/core/theme/app_theme.dart';


class ParticleBurstWidget extends StatefulWidget {
  final Offset origin;
  final VoidCallback onComplete;

  const ParticleBurstWidget({
    super.key,
    required this.origin,
    required this.onComplete,
  });

  @override
  State<ParticleBurstWidget> createState() => _ParticleBurstWidgetState();
}

class _ParticleBurstWidgetState extends State<ParticleBurstWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Particle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _particles = _generateParticles();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )
      ..addListener(() => setState(() {}))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete();
        }
      })
      ..forward();
  }

  List<_Particle> _generateParticles() {
    final colors = [
      AppTheme.primaryColor,
      AppTheme.secondaryColor,
      AppTheme.accentColor,
      AppTheme.warningColor,
      AppTheme.successColor,
      const Color(0xFFE040FB),
      const Color(0xFF40C4FF),
    ];

    return List.generate(30, (i) {
      final angle = _random.nextDouble() * 2 * pi;
      final speed = 100 + _random.nextDouble() * 300;
      return _Particle(
        x: 0,
        y: 0,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed - 50, // slight upward bias
        size: 3 + _random.nextDouble() * 5,
        color: colors[_random.nextInt(colors.length)],
        decay: 0.6 + _random.nextDouble() * 0.4,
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
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _ParticleBurstPainter(
            particles: _particles,
            progress: _controller.value,
            origin: widget.origin,
          ),
        ),
      ),
    );
  }
}

class _Particle {
  double x, y, vx, vy, size;
  final Color color;
  final double decay;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.decay,
  });
}

class _ParticleBurstPainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final Offset origin;

  static const double gravity = 600;
  static const double friction = 0.97;

  _ParticleBurstPainter({
    required this.particles,
    required this.progress,
    required this.origin,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final dt = progress;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    for (final p in particles) {
      // Physics simulation
      final x = origin.dx + p.vx * dt * p.decay;
      final y = origin.dy + p.vy * dt * p.decay + 0.5 * gravity * dt * dt;

      final particleOpacity = opacity * p.decay;
      final particleSize = p.size * (1.0 - progress * 0.5);

      if (particleOpacity <= 0 || particleSize <= 0) continue;

      // Glow
      canvas.drawCircle(
        Offset(x, y),
        particleSize * 2,
        Paint()
          ..color = p.color.withOpacity(particleOpacity * 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );

      // Core particle
      canvas.drawCircle(
        Offset(x, y),
        particleSize,
        Paint()..color = p.color.withOpacity(particleOpacity),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticleBurstPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Overlay helper to show particle burst at a specific position
class ParticleBurstOverlay {
  static OverlayEntry? _entry;

  static void show(BuildContext context, Offset globalPosition) {
    _entry?.remove();

    _entry = OverlayEntry(
      builder: (context) => ParticleBurstWidget(
        origin: globalPosition,
        onComplete: () {
          _entry?.remove();
          _entry = null;
        },
      ),
    );

    Overlay.of(context).insert(_entry!);
  }
}
