// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/lesson_vector_art.dart';
import '../../../data/models/lesson_item.dart';

/// Stage 1 of the Hierarchical Learning Pyramid (Slide 4 & Paper Fig 5):
/// Recognition & Audio Assistance.
class RecognizeStageView extends StatelessWidget {
  const RecognizeStageView({
    super.key,
    required this.item,
    required this.onSpeak,
    required this.onContinue,
  });

  final LessonItem item;
  final VoidCallback onSpeak;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 210,
                    height: 210,
                    decoration: BoxDecoration(
                      color: context.appPrimarySoft.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(36),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: item.shapeId != null
                          ? ShapeVectorIcon(
                              shapeId: item.shapeId!,
                              color: context.appPrimaryInk,
                              size: 132,
                              strokeWidth: 7.5,
                            )
                          : Text(
                              item.symbol,
                              style: TextStyle(
                                fontSize: item.symbol.length > 1 ? 86 : 112,
                                fontWeight: FontWeight.w800,
                                color: context.appPrimaryInk,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: context.appTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (item.countValue != null) ...<Widget>[
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: List<Widget>.generate(
                        item.countValue!,
                        (i) => Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (item.wordPrimary.isNotEmpty)
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: <Widget>[
                        _WordPill(label: item.wordPrimary),
                        if (item.wordSecondary.isNotEmpty)
                          _WordPill(label: item.wordSecondary),
                      ],
                    ),
                  const SizedBox(height: 16),
                  Text(
                    item.hint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: context.appTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: onSpeak,
                    icon: const Icon(Icons.volume_up_rounded),
                    label: const Text('Listen Again'),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: ElevatedButton.icon(
            onPressed: onContinue,
            icon: const Icon(Icons.draw_rounded),
            label: const Text('Next: Trace with Guide'),
          ),
        ),
      ],
    );
  }
}

class _WordPill extends StatelessWidget {
  const _WordPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.appBorder, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: context.appTextPrimary,
        ),
      ),
    );
  }
}
