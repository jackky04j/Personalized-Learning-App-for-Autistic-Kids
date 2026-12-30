// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Crisp lightweight vector glyph preview for Shapes & Lines modules.
/// Eliminates heavy PNG assets to keep APK size and RAM minimal.
class ShapeVectorIcon extends StatelessWidget {
  const ShapeVectorIcon({
    super.key,
    required this.shapeId,
    required this.color,
    this.size = 44,
    this.strokeWidth = 3.2,
    this.filled = false,
  });

  final String shapeId;
  final Color color;
  final double size;
  final double strokeWidth;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ShapePainter(
          shapeId: shapeId,
          color: color,
          strokeWidth: strokeWidth,
          filled: filled,
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  const _ShapePainter({
    required this.shapeId,
    required this.color,
    required this.strokeWidth,
    required this.filled,
  });

  final String shapeId;
  final Color color;
  final double strokeWidth;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pad = strokeWidth + 2;
    final paint = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (shapeId) {
      case 'circle':
        canvas.drawCircle(
          Offset(w / 2, h / 2),
          math.min(w, h) / 2 - pad,
          paint,
        );
      case 'square':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(pad, pad, w - pad, h - pad),
            const Radius.circular(3),
          ),
          paint,
        );
      case 'rectangle':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(pad, h * 0.24, w - pad, h * 0.76),
            const Radius.circular(3),
          ),
          paint,
        );
      case 'triangle':
        final p = Path()
          ..moveTo(w / 2, pad)
          ..lineTo(w - pad, h - pad)
          ..lineTo(pad, h - pad)
          ..close();
        canvas.drawPath(p, paint);
      case 'diamond':
        final p = Path()
          ..moveTo(w / 2, pad)
          ..lineTo(w - pad, h / 2)
          ..lineTo(w / 2, h - pad)
          ..lineTo(pad, h / 2)
          ..close();
        canvas.drawPath(p, paint);
      case 'star':
        final p = Path();
        final cx = w / 2;
        final cy = h / 2;
        final outer = math.min(w, h) / 2 - pad;
        final inner = outer * 0.45;
        for (var i = 0; i < 10; i++) {
          final r = i.isEven ? outer : inner;
          final angle = -math.pi / 2 + i * math.pi / 5;
          final x = cx + r * math.cos(angle);
          final y = cy + r * math.sin(angle);
          if (i == 0) {
            p.moveTo(x, y);
          } else {
            p.lineTo(x, y);
          }
        }
        p.close();
        canvas.drawPath(p, paint);
      case 'standing':
        canvas.drawLine(Offset(w / 2, pad), Offset(w / 2, h - pad), paint);
      case 'sleeping':
        canvas.drawLine(Offset(pad, h / 2), Offset(w - pad, h / 2), paint);
      case 'slant_right':
        canvas.drawLine(Offset(pad, h - pad), Offset(w - pad, pad), paint);
      case 'slant_left':
        canvas.drawLine(Offset(pad, pad), Offset(w - pad, h - pad), paint);
      case 'wave':
        final p = Path()..moveTo(pad, h / 2);
        p.quadraticBezierTo(w * 0.25, pad, w * 0.5, h / 2);
        p.quadraticBezierTo(w * 0.75, h - pad, w - pad, h / 2);
        canvas.drawPath(p, paint..style = PaintingStyle.stroke);
      case 'zigzag':
        final p = Path()
          ..moveTo(pad, h * 0.75)
          ..lineTo(w * 0.3, h * 0.25)
          ..lineTo(w * 0.55, h * 0.75)
          ..lineTo(w * 0.8, h * 0.25)
          ..lineTo(w - pad, h * 0.75);
        canvas.drawPath(p, paint..style = PaintingStyle.stroke);
      default:
        canvas.drawCircle(
          Offset(w / 2, h / 2),
          math.min(w, h) / 2 - pad,
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _ShapePainter oldDelegate) =>
      oldDelegate.shapeId != shapeId ||
      oldDelegate.color != color ||
      oldDelegate.filled != filled;
}
