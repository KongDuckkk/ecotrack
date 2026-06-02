import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class CarbonGauge extends StatefulWidget {
  final double currentCarbon;
  final double maxCarbon;
  final double size;

  const CarbonGauge({
    super.key,
    required this.currentCarbon,
    this.maxCarbon = AppConstants.averageDailyCarbon,
    this.size = 180,
  });

  @override
  State<CarbonGauge> createState() => _CarbonGaugeState();
}

class _CarbonGaugeState extends State<CarbonGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _animation = Tween<double>(begin: 0, end: _ratio).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  double get _ratio =>
      (widget.currentCarbon / widget.maxCarbon).clamp(0.0, 1.0);

  @override
  void didUpdateWidget(CarbonGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentCarbon != widget.currentCarbon) {
      _animation = Tween<double>(
              begin: _animation.value, end: _ratio)
          .animate(CurvedAnimation(
              parent: _controller, curve: Curves.easeOutCubic));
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
        final ratio = _animation.value;
        final color = ratio < 0.4
            ? AppTheme.carbonLow
            : ratio < 0.75
                ? AppTheme.carbonMedium
                : AppTheme.carbonHigh;

        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _GaugePainter(ratio: ratio, color: color),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.currentCarbon.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: widget.size * 0.18,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  Text(
                    'kg CO₂',
                    style: TextStyle(
                      fontSize: widget.size * 0.08,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ratio < 0.4
                        ? '🌟 Xuất sắc'
                        : ratio < 0.75
                            ? '👍 Tốt'
                            : '⚠️ Cao',
                    style: TextStyle(
                      fontSize: widget.size * 0.075,
                      fontWeight: FontWeight.w600,
                      color: color,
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

class _GaugePainter extends CustomPainter {
  final double ratio;
  final Color color;

  _GaugePainter({required this.ratio, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const startAngle = math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Foreground arc
    if (ratio > 0) {
      final fgPaint = Paint()
        ..shader = SweepGradient(
          colors: [color.withOpacity(0.6), color],
          startAngle: startAngle,
          endAngle: startAngle + sweepAngle * ratio,
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..strokeWidth = 12
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle * ratio,
        false,
        fgPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.ratio != ratio || old.color != color;
}
