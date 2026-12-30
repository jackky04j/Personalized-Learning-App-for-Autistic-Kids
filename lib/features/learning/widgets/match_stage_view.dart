// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/utils/star_rating.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/calm_card.dart';
import '../../../core/widgets/lesson_vector_art.dart';
import '../../../data/models/lesson_item.dart';
import '../../../data/seed/curriculum_seed.dart';

/// Stage 4 of the Hierarchical Learning Pyramid (Slide 4 & Paper Fig 5):
/// Matching & Word Association activity.
class MatchStageView extends StatefulWidget {
  const MatchStageView({
    super.key,
    required this.item,
    required this.onCompleted,
    required this.onSpeak,
  });

  final LessonItem item;
  final ValueChanged<int> onCompleted; // Passes earned stars from 1 to 5.
  final ValueChanged<String> onSpeak;

  @override
  State<MatchStageView> createState() => _MatchStageViewState();
}

class _MatchStageViewState extends State<MatchStageView> {
  late List<LessonItem> _options;
  String? _selectedKey;
  bool _answeredRight = false;
  int _wrongTries = 0;

  @override
  void initState() {
    super.initState();
    _buildOptions();
  }

  void _buildOptions() {
    final pool = CurriculumSeed.byModule(widget.item.module)
        .where((e) => e.key != widget.item.key)
        .toList();
    pool.shuffle(Random(widget.item.key.hashCode));
    _options = <LessonItem>[widget.item, ...pool.take(3)]..shuffle();
  }

  String _promptLabel(LessonItem item) {
    if (item.wordPrimary.isNotEmpty) {
      return 'Tap the match for "${item.wordPrimary}"';
    }
    return 'Find "${item.title}"';
  }

  void _pick(LessonItem chosen) {
    if (_answeredRight) return;
    setState(() => _selectedKey = chosen.key);

    if (chosen.key == widget.item.key) {
      setState(() => _answeredRight = true);
      final stars = StarRating.forErrors(_wrongTries);
      widget.onSpeak('Wonderful match! ${widget.item.title}!');
      Future<void>.delayed(const Duration(milliseconds: 550), () {
        if (mounted) widget.onCompleted(stars);
      });
    } else {
      _wrongTries++;
      widget.onSpeak('Almost! Look carefully and try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.moduleGames,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: <Widget>[
                const Text(
                  'Match & Associate',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.moduleGamesInk,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _promptLabel(widget.item),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: context.appTextPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.0,
              ),
              itemCount: _options.length,
              itemBuilder: (context, index) {
                final opt = _options[index];
                final isSelected = _selectedKey == opt.key;
                final isCorrect = opt.key == widget.item.key;
                Color bg = context.appSurface;
                Color border = context.appBorder;
                if (isSelected && isCorrect) {
                  bg = AppColors.successSoft;
                  border = AppColors.success;
                } else if (isSelected && !isCorrect) {
                  bg = AppColors.gentleWarningSoft;
                  border = AppColors.gentleWarning;
                }

                return CalmCard(
                  color: bg,
                  borderColor: border,
                  onTap: () => _pick(opt),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (opt.shapeId != null)
                        ShapeVectorIcon(
                          shapeId: opt.shapeId!,
                          color: context.appPrimaryInk,
                          size: 64,
                          strokeWidth: 4.5,
                        )
                      else
                        Text(
                          opt.symbol,
                          style: TextStyle(
                            fontSize: 54,
                            fontWeight: FontWeight.w800,
                            color: context.appPrimaryInk,
                          ),
                        ),
                      const SizedBox(height: 8),
                      if (isSelected && isCorrect)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                          size: 26,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
