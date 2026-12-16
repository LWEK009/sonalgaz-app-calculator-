import 'dart:math';
import 'package:flutter/material.dart';
import '../app_colors.dart';

class EnergyGauge extends StatelessWidget {
  final double value;
  final double maxValue;

  const EnergyGauge({super.key, required this.value, required this.maxValue});

  @override
  Widget build(BuildContext context) {
    final targetPct = (value / maxValue).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.clamp(160.0, 320.0);
        final gaugeHeight = (availableWidth * 0.65).clamp(120.0, 180.0);

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: targetPct),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, animatedPct, _) {
            final animatedValue = animatedPct * maxValue;
            return SizedBox(
              height: gaugeHeight,
              width: availableWidth,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size(availableWidth, gaugeHeight),
                    painter: _GaugePainter(percentage: animatedPct),
                  ),
                  Positioned(
                    bottom: 16,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            animatedValue.toStringAsFixed(3),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        const Text(
                          'kW',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Positioned(
                    bottom: 0,
                    left: 10,
                    child: Text(
                      '0',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 10,
                    child: Text(
                      '${maxValue.toStringAsFixed(0)} kW',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double percentage;

  _GaugePainter({required this.percentage});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 10);
    final radius = size.width / 2 - 16;

    if (radius <= 0) return;

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi,
      pi,
      false,
      bgPaint,
    );

    // Foreground arc with gradient
    if (percentage > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final gradientPaint = Paint()
        ..shader = const SweepGradient(
          startAngle: 0,
          endAngle: pi,
          colors: [AppColors.cleanBlue, AppColors.energyGreen],
          transform: GradientRotation(pi),
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        pi,
        pi * percentage,
        false,
        gradientPaint,
      );
    }

    // Needle / indicator dot
    final angle = pi + pi * percentage;
    final dotX = center.dx + radius * cos(angle);
    final dotY = center.dy + radius * sin(angle);

    final glowPaint = Paint()
      ..color = AppColors.cleanBlue.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(dotX, dotY), 11, glowPaint);

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final dotBorderPaint = Paint()
      ..color = AppColors.cleanBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(Offset(dotX, dotY), 7, dotPaint);
    canvas.drawCircle(Offset(dotX, dotY), 7, dotBorderPaint);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.percentage != percentage;
}
