// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/calm_card.dart';
import '../../core/widgets/lesson_vector_art.dart';
import '../../core/widgets/star_row.dart';
import '../../data/repositories/app_state.dart';
import '../../data/seed/curriculum_seed.dart';

/// Soft-pastel module list matching Report Fig 3.7 (Alphabets), Fig 3.8 (Numbers),
/// Fig 3.11 (Shapes), and Lines pre-writing strokes.
class ModuleListScreen extends StatelessWidget {
  const ModuleListScreen({super.key, required this.module});

  final String module;

  String get _title {
    switch (module) {
      case 'alphabets':
        return 'Alphabets (A–Z)';
      case 'numbers':
        return 'Numbers (1–10)';
      case 'shapes':
        return 'Shapes List';
      case 'lines':
        return 'Lines & Strokes';
      default:
        return 'Lessons';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = CurriculumSeed.byModule(module);
    final assigned = state.activeChild?.assignedTaskKeys.toSet() ?? <String>{};

    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = items[index];
            final prog = state.progressFor(item.key);
            final stars = prog?.bestStars ?? 0;
            final bg =
                AppColors.rowPastels[index % AppColors.rowPastels.length];
            final isPinned = assigned.contains(item.key);

            return CalmCard(
              color: bg,
              borderColor: context.appTextPrimary.withValues(alpha: 0.08),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              semanticLabel: '${item.title}, $stars out of 5 stars',
              onTap: () {
                state.tts.speak(item.title);
                Navigator.of(context).pushNamed(
                  AppRoutes.learning,
                  arguments: item,
                );
              },
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: context.appTextPrimary,
                                ),
                              ),
                            ),
                            if (isPinned) ...<Widget>[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'Today',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (item.wordPrimary.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            item.wordSecondary.isNotEmpty
                                ? '${item.wordPrimary} • ${item.wordSecondary}'
                                : item.wordPrimary,
                            style: TextStyle(
                              fontSize: 13,
                              color: context.appTextSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  StarRow(stars: stars, size: 22),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: item.shapeId != null
                          ? ShapeVectorIcon(
                              shapeId: item.shapeId!,
                              color: context.appPrimaryInk,
                              size: 40,
                              strokeWidth: 3.0,
                            )
                          : Text(
                              item.symbol,
                              style: TextStyle(
                                fontSize: item.symbol.length > 1 ? 26 : 32,
                                fontWeight: FontWeight.w800,
                                color: context.appPrimaryInk
                                    .withValues(alpha: 0.72),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
