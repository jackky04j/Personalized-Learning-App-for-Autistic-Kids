// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Friendly penguin mascot "Pippo" (referenced in Report Fig 3.5).
/// Rendered purely with [CustomPainter] so it uses zero image heap and
/// scales sharply on any Android screen density.
class PippoMascot extends StatefulWidget {
  const PippoMascot({
    super.key,
    this.size = 132,
    this.happy = false,
    this.animate = true,
  });

  final double size;
  final bool happy;
  final bool animate;

  @override
  State<PippoMascot> createState() => _PippoMascotState();
}

class _PippoMascotState extends State<PippoMascot>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2400),
      )..repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant PippoMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2400),
      )..repeat(reverse: true);
    } else if (!widget.animate && _controller != null) {
      _controller!.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _PippoPainter(wave: 0.0, happy: widget.happy),
          ),
        ),
      );
    }
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return Transform.translate(
            offset: Offset(0, -3.5 * math.sin(controller.value * math.pi)),
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _PippoPainter(
                  wave: controller.value,
                  happy: widget.happy,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PippoPainter extends CustomPainter {
  const _PippoPainter({required this.wave, required this.happy});

  final double wave;
  final bool happy;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // Soft ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.92), width: w * 0.52, height: h * 0.09),
      Paint()..color = const Color(0x181E293B),
    );

    // Feet
    final footPaint = Paint()..color = const Color(0xFFF2994A);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - w * 0.14, h * 0.87), width: w * 0.2, height: h * 0.1),
      footPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + w * 0.14, h * 0.87), width: w * 0.2, height: h * 0.1),
      footPaint,
    );

    final bodyPaint = Paint()..color = const Color(0xFF1F3A5F);
    // Left flipper
    canvas.save();
    canvas.translate(cx - w * 0.26, h * 0.54);
    canvas.rotate(0.28 + wave * 0.08);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(-w * 0.06, h * 0.08), width: w * 0.18, height: h * 0.34),
      bodyPaint,
    );
    canvas.restore();

    // Right flipper (gentle wave)
    canvas.save();
    canvas.translate(cx + w * 0.26, h * 0.54);
    canvas.rotate(happy ? -0.95 - wave * 0.25 : -0.35 - wave * 0.15);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.06, h * 0.08), width: w * 0.18, height: h * 0.34),
      bodyPaint,
    );
    canvas.restore();

    // Torso
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.58), width: w * 0.58, height: h * 0.58),
      bodyPaint,
    );

    // Soft belly
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.62), width: w * 0.4, height: h * 0.42),
      Paint()..color = const Color(0xFFF8FAFC),
    );

    // Scarf (warm sky teal)
    final scarfPaint = Paint()..color = const Color(0xFF38A3A5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, h * 0.48), width: w * 0.48, height: h * 0.1),
        Radius.circular(w * 0.06),
      ),
      scarfPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + w * 0.08, h * 0.48, w * 0.1, h * 0.2),
        Radius.circular(w * 0.04),
      ),
      scarfPaint,
    );

    // Head
    canvas.drawCircle(Offset(cx, h * 0.32), w * 0.25, bodyPaint);

    // Face cream patches
    final cream = Paint()..color = const Color(0xFFF8FAFC);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - w * 0.09, h * 0.33), width: w * 0.2, height: h * 0.22),
      cream,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + w * 0.09, h * 0.33), width: w * 0.2, height: h * 0.22),
      cream,
    );

    // Eyes
    final eyePaint = Paint()..color = const Color(0xFF0F172A);
    final shinePaint = Paint()..color = Colors.white;
    for (final dx in [-w * 0.09, w * 0.09]) {
      final ex = cx + dx;
      final ey = h * 0.31;
      if (happy) {
        final smileEye = Paint()
          ..color = const Color(0xFF0F172A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.032
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCenter(center: Offset(ex, ey + h * 0.015), width: w * 0.09, height: h * 0.07),
          math.pi,
          math.pi,
          false,
          smileEye,
        );
      } else {
        canvas.drawCircle(Offset(ex, ey), w * 0.042, eyePaint);
        canvas.drawCircle(Offset(ex - w * 0.014, ey - h * 0.014), w * 0.016, shinePaint);
      }
    }

    // Rosy cheeks
    final cheek = Paint()..color = const Color(0x66F6A6B2);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - w * 0.16, h * 0.37), width: w * 0.08, height: h * 0.045),
      cheek,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + w * 0.16, h * 0.37), width: w * 0.08, height: h * 0.045),
      cheek,
    );

    // Beak
    final beak = Path()
      ..moveTo(cx - w * 0.065, h * 0.355)
      ..lineTo(cx + w * 0.065, h * 0.355)
      ..lineTo(cx, h * 0.42)
      ..close();
    canvas.drawPath(beak, Paint()..color = const Color(0xFFF6AD3C));

    // Tiny tuft on head
    canvas.drawCircle(Offset(cx, h * 0.09), w * 0.035, bodyPaint);
  }

  @override
  bool shouldRepaint(covariant _PippoPainter oldDelegate) =>
      oldDelegate.wave != wave || oldDelegate.happy != happy;
}
