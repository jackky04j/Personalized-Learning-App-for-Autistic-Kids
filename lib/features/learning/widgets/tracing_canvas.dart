// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/seed/reference_paths.dart';

/// High-performance, memory-light interactive tracing pad implementing
/// Report Fig 3.12 with `RepaintBoundary` isolation and compact stroke sampling.
class TracingCanvas extends StatefulWidget {
  const TracingCanvas({
    super.key,
    required this.referenceStrokes,
    required this.userStrokes,
    required this.showGuide,
    this.animateGuide = false,
    this.demoReplayId = 0,
    this.onGuideInteractionStart,
    required this.onStrokeStart,
    required this.onStrokeUpdate,
    required this.onStrokeEnd,
    required this.onSizeKnown,
    this.strokeColor = AppColors.primary,
  });

  final List<List<Offset>> referenceStrokes;
  final List<List<Offset>> userStrokes;
  final bool showGuide;
  final bool animateGuide;
  final int demoReplayId;
  final VoidCallback? onGuideInteractionStart;
  final ValueChanged<Offset> onStrokeStart;
  final ValueChanged<Offset> onStrokeUpdate;
  final VoidCallback onStrokeEnd;
  final ValueChanged<Size> onSizeKnown;
  final Color strokeColor;

  @override
  State<TracingCanvas> createState() => _TracingCanvasState();
}

class _TracingCanvasState extends State<TracingCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _demoController;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _demoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    _syncDemo();
  }

  @override
  void didUpdateWidget(covariant TracingCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animateGuide != widget.animateGuide ||
        oldWidget.demoReplayId != widget.demoReplayId) {
      _syncDemo(restart: widget.demoReplayId != oldWidget.demoReplayId);
    }
  }

  void _syncDemo({bool restart = false}) {
    if (!widget.animateGuide || _reducedMotion) {
      _demoController.stop();
      _demoController.value = 0;
      return;
    }
    if (restart || _demoController.status == AnimationStatus.dismissed) {
      _demoController.forward(from: 0);
    }
  }

  void _onPanStart(DragStartDetails details) {
    widget.onStrokeStart(details.localPosition);
  }

  void _onPointerDown(PointerDownEvent event) {
    _demoController.stop();
    widget.onGuideInteractionStart?.call();
  }

  @override
  void dispose() {
    _demoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = context.appBorder;
    final userStrokeSnapshot = List<List<Offset>>.unmodifiable(
      widget.userStrokes.map(List<Offset>.unmodifiable),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        WidgetsBinding.instance
            .addPostFrameCallback((_) => widget.onSizeKnown(size));

        return RepaintBoundary(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Listener(
              onPointerDown: _onPointerDown,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: _onPanStart,
                onPanUpdate: (details) =>
                    widget.onStrokeUpdate(details.localPosition),
                onPanEnd: (_) => widget.onStrokeEnd(),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: borderColor, width: 1.5),
                  ),
                  child: AnimatedBuilder(
                    animation: _demoController,
                    builder: (context, _) => CustomPaint(
                      size: size,
                      painter: _TracingPainter(
                        referenceStrokes: widget.referenceStrokes,
                        userStrokes: userStrokeSnapshot,
                        showGuide: widget.showGuide,
                        demoProgress: widget.animateGuide && !_reducedMotion
                            ? _demoController.value
                            : 0,
                        strokeColor: widget.strokeColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TracingPainter extends CustomPainter {
  const _TracingPainter({
    required this.referenceStrokes,
    required this.userStrokes,
    required this.showGuide,
    required this.demoProgress,
    required this.strokeColor,
  });

  final List<List<Offset>> referenceStrokes;
  final List<List<Offset>> userStrokes;
  final bool showGuide;
  final double demoProgress;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / ReferencePaths.canvasSize;
    final sy = size.height / ReferencePaths.canvasSize;

    // Subtle calming notebook guidelines
    final rulePaint = Paint()
      ..color = const Color(0xFFEBF0F6)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(16, size.height * 0.2),
      Offset(size.width - 16, size.height * 0.2),
      rulePaint,
    );
    canvas.drawLine(
      Offset(16, size.height * 0.5),
      Offset(size.width - 16, size.height * 0.5),
      rulePaint..color = const Color(0xFFDCE6F2),
    );
    canvas.drawLine(
      Offset(16, size.height * 0.8),
      Offset(size.width - 16, size.height * 0.8),
      rulePaint..color = const Color(0xFFEBF0F6),
    );

    // Guided ideal path (shown in Guided Trace stage or when Hint is tapped)
    if (showGuide) {
      final trackPaint = Paint()
        ..color = const Color(0xFFDCE4EE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final dashPaint = Paint()
        ..color = const Color(0xFF94A3B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;

      for (var s = 0; s < referenceStrokes.length; s++) {
        final rawStroke = referenceStrokes[s];
        if (rawStroke.isEmpty) continue;
        final scaled =
            rawStroke.map((p) => Offset(p.dx * sx, p.dy * sy)).toList();

        final path = Path()..moveTo(scaled.first.dx, scaled.first.dy);
        for (var i = 1; i < scaled.length; i++) {
          path.lineTo(scaled[i].dx, scaled[i].dy);
        }
        canvas.drawPath(path, trackPaint);
        _drawDashedPath(canvas, path, dashPaint, dashLength: 6, gapLength: 7);

        final guideDots = ReferencePaths.flattenDense(
          <List<Offset>>[rawStroke],
          step: 18,
        );
        for (final point in guideDots) {
          canvas.drawCircle(
            Offset(point.dx * sx, point.dy * sy),
            2.8,
            Paint()..color = const Color(0xFF7187A1),
          );
        }

        // Start point blue dot with gentle stroke index (Report Fig 3.12)
        final start = scaled.first;
        canvas.drawCircle(
          start,
          11,
          Paint()..color = const Color(0xFF2B6CB0),
        );
        canvas.drawCircle(
          start,
          5.5,
          Paint()..color = Colors.white,
        );
        final orderLabel = TextPainter(
          text: TextSpan(
            text: '${s + 1}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final labelCenter = start + const Offset(17, -16);
        canvas.drawCircle(
          labelCenter,
          10,
          Paint()..color = const Color(0xFF2B6CB0),
        );
        orderLabel.paint(
          canvas,
          labelCenter - Offset(orderLabel.width / 2, orderLabel.height / 2),
        );

        // End point soft green dot
        final end = scaled.last;
        if ((end - start).distance > 18) {
          canvas.drawCircle(
            end,
            6.5,
            Paint()..color = const Color(0xFF48BB78),
          );
        }
      }

      if (demoProgress > 0) {
        _drawAnimatedDemo(canvas, sx, sy);
      }
    }

    // User drawn strokes
    final userPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final stroke in userStrokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(
          stroke.first,
          7,
          Paint()..color = strokeColor,
        );
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, userPaint);
    }
  }

  void _drawAnimatedDemo(Canvas canvas, double sx, double sy) {
    final paths = referenceStrokes.map((stroke) {
      final path = Path();
      if (stroke.isNotEmpty) {
        path.moveTo(stroke.first.dx * sx, stroke.first.dy * sy);
        for (final point in stroke.skip(1)) {
          path.lineTo(point.dx * sx, point.dy * sy);
        }
      }
      return path;
    }).toList(growable: false);
    final metrics = paths.expand((path) => path.computeMetrics()).toList();
    final totalLength =
        metrics.fold<double>(0, (sum, metric) => sum + metric.length);
    if (totalLength == 0) return;

    var remaining = totalLength * demoProgress;
    final demoPaint = Paint()
      ..color = const Color(0xFF36A3A5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final markerPaint = Paint()..color = const Color(0xFFF2994A);

    for (final metric in metrics) {
      final drawnLength = remaining.clamp(0.0, metric.length);
      if (drawnLength > 0) {
        canvas.drawPath(metric.extractPath(0, drawnLength), demoPaint);
      }
      if (remaining <= metric.length) {
        final tangent = metric.getTangentForOffset(drawnLength);
        if (tangent != null) {
          canvas.drawCircle(tangent.position, 8, markerPaint);
          canvas.drawCircle(
            tangent.position,
            3,
            Paint()..color = Colors.white,
          );
        }
        break;
      }
      remaining -= metric.length;
    }
  }

  void _drawDashedPath(
    Canvas canvas,
    Path source,
    Paint paint, {
    required double dashLength,
    required double gapLength,
  }) {
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TracingPainter oldDelegate) =>
      oldDelegate.referenceStrokes != referenceStrokes ||
      oldDelegate.userStrokes != userStrokes ||
      oldDelegate.showGuide != showGuide ||
      oldDelegate.demoProgress != demoProgress ||
      oldDelegate.strokeColor != strokeColor;
}
