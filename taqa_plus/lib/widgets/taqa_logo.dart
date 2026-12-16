import 'dart:math' as math;
import 'package:flutter/material.dart';

class TaqaLogo extends StatelessWidget {
  final double size;
  final bool showGlow;

  const TaqaLogo({
    super.key,
    this.size = 100,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(size * 0.28);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // 1. Multi-layered Ambient Glow
          if (showGlow) ...[
            Container(
              width: size * 0.95,
              height: size * 0.95,
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00E5FF).withValues(alpha: 0.5),
                    blurRadius: size * 0.45,
                    spreadRadius: size * 0.08,
                  ),
                  BoxShadow(
                    color: const Color(0xFF00E676).withValues(alpha: 0.4),
                    blurRadius: size * 0.35,
                    offset: Offset(size * 0.08, size * 0.08),
                  ),
                ],
              ),
            ),
          ],

          // 2. Base Container with Cyber Shield Border
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: const RadialGradient(
                center: Alignment(-0.2, -0.3),
                radius: 1.1,
                colors: [
                  Color(0xFF163E69),
                  Color(0xFF0B2139),
                  Color(0xFF040F1B),
                ],
              ),
              borderRadius: borderRadius,
              border: Border.all(
                width: size * 0.03,
                color: const Color(0xFF00E5FF).withValues(alpha: 0.7),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: size * 0.15,
                  offset: Offset(0, size * 0.06),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(size * 0.25),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // High-tech Electric Cyber Background & Rings
                  CustomPaint(
                    size: Size(size, size),
                    painter: _CyberElectricRingPainter(
                      color: const Color(0xFF00E676),
                      accentColor: const Color(0xFF00E5FF),
                    ),
                  ),

                  // Geometric 3D Custom Lightning Bolt
                  CustomPaint(
                    size: Size(size * 0.65, size * 0.72),
                    painter: _Lightning3DPainter(),
                  ),

                  // Integrated "PLUS" (+) Tech Badge
                  Positioned(
                    right: size * 0.08,
                    bottom: size * 0.08,
                    child: Container(
                      width: size * 0.32,
                      height: size * 0.32,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF00E676),
                            Color(0xFF00B0FF),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: size * 0.025,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00E676).withValues(alpha: 0.7),
                            blurRadius: size * 0.12,
                            spreadRadius: 1,
                          ),
                          BoxShadow(
                            color: const Color(0xFF00B0FF).withValues(alpha: 0.5),
                            blurRadius: size * 0.08,
                            offset: const Offset(1, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: CustomPaint(
                          size: Size(size * 0.16, size * 0.16),
                          painter: _PlusIconPainter(),
                        ),
                      ),
                    ),
                  ),

                  // Top Glassmorphic Specular Flare
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: size * 0.42,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.28),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(size * 0.25),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CyberElectricRingPainter extends CustomPainter {
  final Color color;
  final Color accentColor;

  _CyberElectricRingPainter({
    required this.color,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 1. Outer Orbit Track
    final radiusOuter = size.width * 0.39;
    final outerPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.015;
    canvas.drawCircle(center, radiusOuter, outerPaint);

    // 2. Inner Orbit Track
    final radiusInner = size.width * 0.30;
    final innerPaint = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.012;
    canvas.drawCircle(center, radiusInner, innerPaint);

    // 3. Electric Radial Energy Beams (8 rays)
    final rayPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.12)
      ..strokeWidth = 1.0;
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi) / 4;
      final p1 = Offset(
        center.dx + radiusInner * math.cos(angle),
        center.dy + radiusInner * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + (size.width * 0.46) * math.cos(angle),
        center.dy + (size.width * 0.46) * math.sin(angle),
      );
      canvas.drawLine(p1, p2, rayPaint);
    }

    // 4. Glowing Orbital Energy Nodes (6 nodes)
    final nodeGlowPaint = Paint()..style = PaintingStyle.fill;
    final nodeCorePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 6; i++) {
      final angle = (i * math.pi) / 3;
      final x = center.dx + radiusOuter * math.cos(angle);
      final y = center.dy + radiusOuter * math.sin(angle);

      // Node outer glow
      nodeGlowPaint.color = (i % 2 == 0 ? accentColor : color).withValues(alpha: 0.6);
      canvas.drawCircle(Offset(x, y), size.width * 0.035, nodeGlowPaint);

      // Node core
      canvas.drawCircle(Offset(x, y), size.width * 0.018, nodeCorePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CyberElectricRingPainter oldDelegate) => false;
}

class _Lightning3DPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Define 3D Lightning Bolt Points
    final top = Offset(w * 0.58, h * 0.02);
    final topBendLeft = Offset(w * 0.16, h * 0.44);
    final midInLeft = Offset(w * 0.42, h * 0.44);
    final bottomTip = Offset(w * 0.38, h * 0.98);
    final midInRight = Offset(w * 0.84, h * 0.48);
    final topBendRight = Offset(w * 0.56, h * 0.48);

    // Central spine points for 3D faceting
    final spineTop = Offset(w * 0.58, h * 0.02);
    final spineMid = Offset(w * 0.48, h * 0.46);
    final spineBottom = Offset(w * 0.38, h * 0.98);

    // Left Facet (Golden Neon Highlight)
    final leftPath = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(topBendLeft.dx, topBendLeft.dy)
      ..lineTo(midInLeft.dx, midInLeft.dy)
      ..lineTo(bottomTip.dx, bottomTip.dy)
      ..lineTo(spineMid.dx, spineMid.dy)
      ..close();

    final leftGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [
        Color(0xFFFFF9C4), // luminous electric gold
        Color(0xFFFFEE58), // bright yellow
        Color(0xFF76FF03), // energetic lime neon
      ],
    );

    final leftPaint = Paint()
      ..shader = leftGradient.createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // Right Facet (Cyan to Blue Electric Depth)
    final rightPath = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(spineMid.dx, spineMid.dy)
      ..lineTo(bottomTip.dx, bottomTip.dy)
      ..lineTo(midInRight.dx, midInRight.dy)
      ..lineTo(topBendRight.dx, topBendRight.dy)
      ..close();

    final rightGradient = LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: const [
        Color(0xFF80D8FF), // electric soft cyan
        Color(0xFF00E5FF), // vivid electric cyan
        Color(0xFF00B0FF), // deep tech electric blue
      ],
    );

    final rightPaint = Paint()
      ..shader = rightGradient.createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // Underneath shadow for 3D elevation
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    canvas.drawPath(leftPath, shadowPaint);
    canvas.drawPath(rightPath, shadowPaint);

    // Draw main facets
    canvas.drawPath(rightPath, rightPaint);
    canvas.drawPath(leftPath, leftPaint);

    // Crisp White Energy Edge / Spine Highlight
    final spineLinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = w * 0.03
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final spinePath = Path()
      ..moveTo(spineTop.dx, spineTop.dy)
      ..lineTo(spineMid.dx, spineMid.dy)
      ..lineTo(spineBottom.dx, spineBottom.dy);

    canvas.drawPath(spinePath, spineLinePaint);
  }

  @override
  bool shouldRepaint(covariant _Lightning3DPainter oldDelegate) => false;
}

class _PlusIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = size.width * 0.28
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    // Horizontal arm
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), paint);
    // Vertical arm
    canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant _PlusIconPainter oldDelegate) => false;
}

