// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ModuleBarDatum {
  const ModuleBarDatum({
    required this.label,
    required this.completed,
    required this.total,
    required this.color,
  });

  final String label;
  final int completed;
  final int total;
  final Color color;
}

/// Lightweight custom-painted progress bar chart keeping APK & RAM overhead tiny
/// compared to third-party charting packages.
class ModuleProgressChart extends StatelessWidget {
  const ModuleProgressChart({super.key, required this.data});

  final List<ModuleBarDatum> data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: data.map((d) {
        final ratio =
            d.total <= 0 ? 0.0 : (d.completed / d.total).clamp(0.0, 1.0);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    d.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: context.appTextPrimary,
                    ),
                  ),
                  Text(
                    '${d.completed} / ${d.total} (${(ratio * 100).round()}%)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.appTextSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 10,
                width: double.infinity,
                child: CustomPaint(
                  painter: _BarPainter(
                    ratio: ratio,
                    color: d.color,
                    backgroundColor: context.appSurfaceMuted,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.ratio,
    required this.color,
    required this.backgroundColor,
  });

  final double ratio;
  final Color color;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(size.height / 2),
    );
    canvas.drawRRect(bg, Paint()..color = backgroundColor);
    if (ratio > 0) {
      final fillWidth = (size.width * ratio).clamp(size.height, size.width);
      final fg = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, fillWidth, size.height),
        Radius.circular(size.height / 2),
      );
      canvas.drawRRect(fg, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter oldDelegate) =>
      oldDelegate.ratio != ratio ||
      oldDelegate.color != color ||
      oldDelegate.backgroundColor != backgroundColor;
}
