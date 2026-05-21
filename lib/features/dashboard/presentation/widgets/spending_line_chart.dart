import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:spend_arc/core/theme/app_theme.dart';
import 'package:spend_arc/features/dashboard/domain/entities/spending_summary.dart';


class SpendingLineChart extends StatefulWidget {
  final List<DailySpending> data;

  const SpendingLineChart({super.key, required this.data});

  @override
  State<SpendingLineChart> createState() => _SpendingLineChartState();
}

class _SpendingLineChartState extends State<SpendingLineChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pathAnimation;
  int? _touchedIndex;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _pathAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(SpendingLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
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
    return GestureDetector(
      onPanUpdate: (details) {
        final box = context.findRenderObject() as RenderBox;
        final localPos = box.globalToLocal(details.globalPosition);
        _findClosestPoint(localPos, box.size);
      },
      onPanEnd: (_) => setState(() => _touchedIndex = null),
      child: AnimatedBuilder(
        animation: _pathAnimation,
        builder: (context, _) {
          return CustomPaint(
            size: const Size(double.infinity, 200),
            painter: _LineChartPainter(
              data: widget.data,
              animationProgress: _pathAnimation.value,
              touchedIndex: _touchedIndex,
            ),
          );
        },
      ),
    );
  }

  void _findClosestPoint(Offset position, Size size) {
    if (widget.data.isEmpty) return;

    const padding = 32.0;
    final chartWidth = size.width - padding * 2;
    final stepX = widget.data.length > 1
        ? chartWidth / (widget.data.length - 1)
        : chartWidth;

    int closest = 0;
    double minDist = double.infinity;

    for (int i = 0; i < widget.data.length; i++) {
      final x = padding + i * stepX;
      final dist = (position.dx - x).abs();
      if (dist < minDist) {
        minDist = dist;
        closest = i;
      }
    }

    if (minDist < 40) {
      setState(() => _touchedIndex = closest);
    }
  }
}

class _LineChartPainter extends CustomPainter {
  final List<DailySpending> data;
  final double animationProgress;
  final int? touchedIndex;

  _LineChartPainter({
    required this.data,
    required this.animationProgress,
    this.touchedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const padding = 32.0;
    final chartWidth = size.width - padding * 2;
    final chartHeight = size.height - padding * 2;

    final maxAmount = data.map((d) => d.amount).reduce(max);
    final normalizedMax = maxAmount > 0 ? maxAmount : 1.0;

    // Calculate points
    final points = <Offset>[];
    final stepX = data.length > 1
        ? chartWidth / (data.length - 1)
        : chartWidth / 2;

    for (int i = 0; i < data.length; i++) {
      final x = padding + i * stepX;
      final y = padding + chartHeight -
          (data[i].amount / normalizedMax * chartHeight);
      points.add(Offset(x, y));
    }

    // Draw grid lines
    _drawGridLines(canvas, size, padding, chartHeight, normalizedMax);

    // Draw day labels
    _drawDayLabels(canvas, size, padding, stepX);

    // Build cubic Bézier path
    final path = _buildCubicPath(points);

    // Animate path using PathMetrics
    final pathMetrics = path.computeMetrics().first;
    final animatedLength = pathMetrics.length * animationProgress;
    final animatedPath = pathMetrics.extractPath(0, animatedLength);

    // Draw gradient fill under curve
    _drawGradientFill(canvas, size, animatedPath, padding, chartHeight);

    // Draw the line
    final linePaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(animatedPath, linePaint);

    // Draw data points
    if (animationProgress > 0.8) {
      final pointOpacity = ((animationProgress - 0.8) / 0.2).clamp(0.0, 1.0);
      _drawDataPoints(canvas, points, pointOpacity);
    }

    // Draw tooltip for touched point
    if (touchedIndex != null && touchedIndex! < points.length) {
      _drawTooltip(canvas, points[touchedIndex!], data[touchedIndex!]);
    }
  }

  void _drawGridLines(
    Canvas canvas, Size size, double padding,
    double chartHeight, double maxAmount,
  ) {
    final gridPaint = Paint()
      ..color = AppTheme.bgCardLight.withOpacity(0.5)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = padding + (chartHeight / 4) * i;
      canvas.drawLine(
        Offset(padding, y),
        Offset(size.width - padding, y),
        gridPaint,
      );
    }
  }

  void _drawDayLabels(
    Canvas canvas, Size size, double padding, double stepX,
  ) {
    for (int i = 0; i < data.length; i++) {
      final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final dayIndex = data[i].date.weekday - 1;
      final label = dayNames[dayIndex];

      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 10,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(padding + i * stepX - textPainter.width / 2, size.height - 16),
      );
    }
  }

  Path _buildCubicPath(List<Offset> points) {
    final path = Path();
    if (points.isEmpty) return path;

    path.moveTo(points[0].dx, points[0].dy);

    if (points.length == 1) return path;

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = i > 0 ? points[i - 1] : points[i];
      final p1 = points[i];
      final p2 = points[i + 1];
      final p3 = i + 2 < points.length ? points[i + 2] : points[i + 1];

      // Catmull-Rom to cubic Bézier control points
      final cp1x = p1.dx + (p2.dx - p0.dx) / 6;
      final cp1y = p1.dy + (p2.dy - p0.dy) / 6;
      final cp2x = p2.dx - (p3.dx - p1.dx) / 6;
      final cp2y = p2.dy - (p3.dy - p1.dy) / 6;

      path.cubicTo(cp1x, cp1y, cp2x, cp2y, p2.dx, p2.dy);
    }

    return path;
  }

  void _drawGradientFill(
    Canvas canvas, Size size, Path linePath,
    double padding, double chartHeight,
  ) {
    final fillPath = Path.from(linePath);
    final metrics = linePath.computeMetrics();
    if (metrics.isEmpty) return;

    final lastPoint = metrics.first.getTangentForOffset(
      metrics.first.length,
    )?.position;
    if (lastPoint == null) return;

    fillPath.lineTo(lastPoint.dx, padding + chartHeight);
    // Get the first point
    final firstMetric = metrics.first;
    final firstPoint = firstMetric.getTangentForOffset(0)?.position;
    if (firstPoint != null) {
      fillPath.lineTo(firstPoint.dx, padding + chartHeight);
    }
    fillPath.close();

    final fillPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, padding),
        Offset(0, padding + chartHeight),
        [
          AppTheme.primaryColor.withOpacity(0.3),
          AppTheme.primaryColor.withOpacity(0.0),
        ],
      );

    canvas.drawPath(fillPath, fillPaint);
  }

  void _drawDataPoints(
    Canvas canvas, List<Offset> points, double opacity,
  ) {
    for (int i = 0; i < points.length; i++) {
      // Outer glow
      canvas.drawCircle(
        points[i],
        8,
        Paint()
          ..color = AppTheme.primaryColor.withOpacity(0.2 * opacity)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      // Outer circle
      canvas.drawCircle(
        points[i],
        5,
        Paint()..color = AppTheme.primaryColor.withOpacity(opacity),
      );
      // Inner circle
      canvas.drawCircle(
        points[i],
        3,
        Paint()..color = AppTheme.bgDark.withOpacity(opacity),
      );
    }
  }

  void _drawTooltip(Canvas canvas, Offset point, DailySpending spending) {
    final text = '৳${spending.amount.toStringAsFixed(0)}';
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final bgRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(point.dx, point.dy - 28),
        width: textPainter.width + 16,
        height: 24,
      ),
      const Radius.circular(8),
    );

    canvas.drawRRect(
      bgRect,
      Paint()..color = AppTheme.bgCardLight,
    );
    canvas.drawRRect(
      bgRect,
      Paint()
        ..color = AppTheme.primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    textPainter.paint(
      canvas,
      Offset(
        point.dx - textPainter.width / 2,
        point.dy - 28 - textPainter.height / 2,
      ),
    );

    // Highlight dot
    canvas.drawCircle(point, 7, Paint()..color = AppTheme.primaryColor);
    canvas.drawCircle(point, 4, Paint()..color = AppTheme.bgDark);
  }

  @override
  bool shouldRepaint(_LineChartPainter oldDelegate) {
    return oldDelegate.animationProgress != animationProgress ||
        oldDelegate.touchedIndex != touchedIndex ||
        oldDelegate.data != data;
  }
}
