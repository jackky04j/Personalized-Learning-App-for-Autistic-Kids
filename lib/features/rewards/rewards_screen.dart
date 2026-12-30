// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/calm_card.dart';
import '../../core/widgets/pippo_mascot.dart';
import '../../data/repositories/app_state.dart';
import '../../data/seed/curriculum_seed.dart';

/// Gamification & Achievement Badges showcase (Report Sec. 3.3.3).
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  IconData _iconFor(String name) {
    switch (name) {
      case 'rocket':
        return Icons.rocket_launch_rounded;
      case 'brush':
        return Icons.brush_rounded;
      case 'flame':
        return Icons.local_fire_department_rounded;
      case 'star':
        return Icons.star_rounded;
      case 'abc':
        return Icons.abc_rounded;
      case 'numbers':
        return Icons.pin_rounded;
      case 'shapes':
        return Icons.category_rounded;
      case 'spa':
        return Icons.spa_rounded;
      default:
        return Icons.emoji_events_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final child = state.activeChild;
    final unlocked = state.unlockedBadgeIds;

    return Scaffold(
      appBar: AppBar(title: const Text('My Rewards')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            CalmCard(
              color: AppColors.moduleGames,
              borderColor: AppColors.moduleGamesInk.withValues(alpha: 0.25),
              child: Row(
                children: <Widget>[
                  PippoMascot(
                    size: 76,
                    happy: true,
                    animate: !state.sensory.reducedMotion,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${child?.totalStars ?? 0} Stars Earned',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.moduleGamesInk,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${child?.streakCount ?? 0}-day streak  •  ${unlocked.length} / ${CurriculumSeed.badges.length} badges',
                          style: TextStyle(
                            color: context.appTextSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Achievement Badges',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.96,
              ),
              itemCount: CurriculumSeed.badges.length,
              itemBuilder: (context, index) {
                final badge = CurriculumSeed.badges[index];
                final isUnlocked = unlocked.contains(badge.id);
                final color = AppColors.fromHex(badge.colorHex);
                return CalmCard(
                  color:
                      isUnlocked ? context.appSurface : context.appSurfaceMuted,
                  borderColor: isUnlocked ? color : context.appBorder,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: isUnlocked
                              ? color.withValues(alpha: 0.16)
                              : context.appBorder.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isUnlocked
                              ? _iconFor(badge.iconName)
                              : Icons.lock_rounded,
                          size: 30,
                          color: isUnlocked ? color : context.appTextMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        badge.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isUnlocked
                              ? context.appTextPrimary
                              : context.appTextMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        badge.description,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.appTextSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
