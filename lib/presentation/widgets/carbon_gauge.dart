import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:ecotrack/core/theme/app_theme.dart';
import 'package:ecotrack/core/constants/app_constants.dart';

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

class _CarbonGaugeState extends State<CarbonGauge> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  double get _ratio => (widget.currentCarbon / widget.maxCarbon).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _anim = Tween<double>(begin: 0, end: _ratio).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(CarbonGauge old) {
    super.didUpdateWidget(old);
    if (old.currentCarbon != widget.currentCarbon) {
      _anim = Tween<double>(begin: _anim.value, end: _ratio).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
      _ctrl..reset()..forward();
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final r = _anim.value;
        final color = r < 0.4 ? AppTheme.carbonLow : r < 0.75 ? AppTheme.carbonMedium : AppTheme.carbonHigh;
        return SizedBox(
          width: widget.size, height: widget.size,
          child: CustomPaint(
            painter: _GaugePainter(ratio: r, color: color),
            child: Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(widget.currentCarbon.toStringAsFixed(1),
                    style: TextStyle(fontSize: widget.size * 0.18, fontWeight: FontWeight.w800, color: color)),
                Text('kg CO2', style: TextStyle(fontSize: widget.size * 0.08, color: AppTheme.textSecondary)),
                const SizedBox(height: 4),
                Text(r < 0.4 ? 'Xuat sac' : r < 0.75 ? 'Tot' : 'Cao',
                    style: TextStyle(fontSize: widget.size * 0.075, fontWeight: FontWeight.w600, color: color)),
              ]),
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
    const start = math.pi * 0.75;
    const sweep = math.pi * 1.5;

    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweep, false,
        Paint()..color = Colors.grey.shade200..strokeWidth = 14..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);

    if (ratio > 0) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweep * ratio, false,
          Paint()
            ..shader = SweepGradient(colors: [color.withOpacity(0.5), color], startAngle: start, endAngle: start + sweep * ratio)
                .createShader(Rect.fromCircle(center: center, radius: radius))
            ..strokeWidth = 14..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.ratio != ratio || old.color != color;
}
