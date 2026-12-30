// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Calming, generous-target card used across the home hub and lists.
class CalmCard extends StatefulWidget {
  const CalmCard({
    super.key,
    required this.child,
    this.color,
    this.borderColor,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final Color? color;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<CalmCard> createState() => _CalmCardState();
}

class _CalmCardState extends State<CalmCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final card = Material(
      color: widget.color ?? context.appSurface,
      borderRadius: BorderRadius.circular(widget.radius),
      child: InkWell(
        onTap: widget.onTap,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _pressed = true),
        onTapUp: widget.onTap == null
            ? null
            : (_) => setState(() => _pressed = false),
        onTapCancel: widget.onTap == null
            ? null
            : () => setState(() => _pressed = false),
        borderRadius: BorderRadius.circular(widget.radius),
        child: AnimatedScale(
          scale: _pressed && !reducedMotion ? 0.985 : 1,
          duration: Duration(milliseconds: reducedMotion ? 0 : 110),
          curve: Curves.easeOut,
          child: Container(
            padding: widget.padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              border: Border.all(
                color: widget.borderColor ?? context.appBorder,
                width: 1.2,
              ),
            ),
            child: widget.child,
          ),
        ),
      ),
    );

    if (widget.semanticLabel == null) return card;
    return Semantics(
      label: widget.semanticLabel,
      button: widget.onTap != null,
      child: card,
    );
  }
}
