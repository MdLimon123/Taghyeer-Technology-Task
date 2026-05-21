import 'dart:math';
import 'package:flutter/material.dart';
import 'package:spend_arc/core/theme/app_theme.dart';

class ArcMeterWidget extends StatefulWidget {
  final double percent; // 0.0 to 1.0+
  final double totalSpent;
  final double budget;

  const ArcMeterWidget({
    super.key,
    required this.percent,
    required this.totalSpent,
    required this.budget,
  });

  @override
  State<ArcMeterWidget> createState() => _ArcMeterWidgetState();
}

class _ArcMeterWidgetState extends State<ArcMeterWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _oldPercent = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = Tween<double>(begin: 0, end: widget.percent).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(ArcMeterWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percent != widget.percent) {
      _oldPercent = oldWidget.percent;
      _animation = Tween<double>(
        begin: _oldPercent,
        end: widget.percent,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: 220,
          height: 220,
          child: CustomPaint(
            painter: _ArcMeterPainter(
              percent: _animation.value,
              backgroundColor: AppTheme.bgCardLight,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(_animation.value * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '৳${widget.totalSpent.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  Text(
                    'of ৳${widget.budget.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ArcMeterPainter extends CustomPainter {
  final double percent;
  final Color backgroundColor;

  _ArcMeterPainter({
    required this.percent,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 16;
    const strokeWidth = 14.0;
    const startAngle = 135.0 * (pi / 180); // Start from bottom-left
    const sweepRange = 270.0 * (pi / 180); // 270 degree arc

    // Background arc
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepRange,
      false,
      bgPaint,
    );

    // Foreground gradient arc
    final sweepAngle = sweepRange * percent.clamp(0.0, 1.0);

    // Color changes based on usage
    final Color startColor;
    final Color endColor;
    if (percent <= 0.5) {
      startColor = AppTheme.successColor;
      endColor = const Color(0xFF69F0AE);
    } else if (percent <= 0.8) {
      startColor = AppTheme.warningColor;
      endColor = const Color(0xFFFFD54F);
    } else {
      startColor = AppTheme.accentColor;
      endColor = const Color(0xFFFF8A65);
    }

    final gradient = SweepGradient(
      startAngle: startAngle,
      endAngle: startAngle + sweepAngle,
      colors: [startColor, endColor],
    );

    final fgPaint = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (sweepAngle > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        fgPaint,
      );
    }

    // Glow effect at the end of arc
    if (percent > 0) {
      final endAnglePos = startAngle + sweepAngle;
      final glowX = center.dx + radius * cos(endAnglePos);
      final glowY = center.dy + radius * sin(endAnglePos);

      final glowPaint = Paint()
        ..color = endColor.withOpacity(0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

      canvas.drawCircle(Offset(glowX, glowY), 8, glowPaint);
    }
  }


  @override
  bool shouldRepaint(_ArcMeterPainter oldDelegate) {
    return oldDelegate.percent != percent ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
