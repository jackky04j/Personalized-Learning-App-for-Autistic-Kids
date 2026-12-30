// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/calm_card.dart';
import '../../core/widgets/parent_gate_dialog.dart';
import '../../core/widgets/pippo_mascot.dart';
import '../../data/repositories/app_state.dart';
import '../../data/seed/curriculum_seed.dart';

/// Home Hub faithfully inspired by Report Fig 3.6 & Presentation Slide 7:
/// "Your Tasks for Today", daily streak banner, adaptive Daily Task CTA,
/// pastel module grid (Numbers, Shapes, Lines, Alphabets, Poems, Voices,
/// Games & Colors, Calm Break), Rewards shortcut, and Parent-Gated Dashboard.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final child = state.activeChild;
    if (child == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final nextLesson = state.recommendedLesson;
    final reducedMotion = child.sensoryProfile.reducedMotion;
    final todayLessons = state.todaySession?.lessonsCompleted ?? 0;
    final goal = child.sensoryProfile.dailyGoalLessons;

    final modules = <_ModuleTileData>[
      _ModuleTileData(
        title: 'Numbers',
        subtitle:
            '${state.completedCountForModule('numbers')} / ${CurriculumSeed.numbers.length}',
        color: AppColors.moduleNumbers,
        ink: AppColors.moduleNumbersInk,
        icon: Icons.looks_one_rounded,
        route: AppRoutes.numbers,
      ),
      _ModuleTileData(
        title: 'Shapes',
        subtitle:
            '${state.completedCountForModule('shapes')} / ${CurriculumSeed.shapes.length}',
        color: AppColors.moduleShapes,
        ink: AppColors.moduleShapesInk,
        icon: Icons.category_rounded,
        route: AppRoutes.shapes,
      ),
      _ModuleTileData(
        title: 'Lines',
        subtitle:
            '${state.completedCountForModule('lines')} / ${CurriculumSeed.lines.length}',
        color: AppColors.moduleLines,
        ink: AppColors.moduleLinesInk,
        icon: Icons.gesture_rounded,
        route: AppRoutes.lines,
      ),
      _ModuleTileData(
        title: 'Alphabets',
        subtitle:
            '${state.completedCountForModule('alphabets')} / ${CurriculumSeed.alphabets.length}',
        color: AppColors.moduleAlphabets,
        ink: AppColors.moduleAlphabetsInk,
        icon: Icons.abc_rounded,
        route: AppRoutes.alphabets,
      ),
      _ModuleTileData(
        title: 'Poems',
        subtitle:
            '${state.completedCountForModule('poems')} / ${CurriculumSeed.poems.length}',
        color: AppColors.modulePoems,
        ink: AppColors.modulePoemsInk,
        icon: Icons.music_note_rounded,
        route: AppRoutes.poems,
      ),
      _ModuleTileData(
        title: 'Voices',
        subtitle: child.sensoryProfile.voiceGender == 'male'
            ? 'Male voice'
            : 'Female voice',
        color: AppColors.moduleVoices,
        ink: AppColors.moduleVoicesInk,
        icon: Icons.record_voice_over_rounded,
        route: AppRoutes.voices,
      ),
      const _ModuleTileData(
        title: 'Games & Colors',
        subtitle: 'Match & Play',
        color: AppColors.moduleGames,
        ink: AppColors.moduleGamesInk,
        icon: Icons.extension_rounded,
        route: AppRoutes.games,
      ),
      const _ModuleTileData(
        title: 'Calm Break',
        subtitle: 'Breathe & Rest',
        color: AppColors.moduleCalm,
        ink: AppColors.moduleCalmInk,
        icon: Icons.spa_rounded,
        route: AppRoutes.calm,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Header row
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Hi, ${child.name}!',
                                style:
                                    Theme.of(context).textTheme.headlineMedium,
                              ),
                              Text(
                                'Your Tasks for Today',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: context.appTextSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Rewards & Badges',
                          onPressed: () => Navigator.of(context)
                              .pushNamed(AppRoutes.rewards),
                          icon: const Icon(
                            Icons.emoji_events_rounded,
                            color: AppColors.goldStar,
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton.filledTonal(
                          tooltip: 'Guardian Dashboard',
                          onPressed: () async {
                            final allowed = await showParentGateDialog(context);
                            if (allowed && context.mounted) {
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.guardian);
                            }
                          },
                          icon: const Icon(
                            Icons.shield_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Gentle screen-time break banner
                    if (state.shouldSuggestBreak) ...<Widget>[
                      CalmCard(
                        color: AppColors.moduleCalm,
                        borderColor:
                            AppColors.moduleCalmInk.withValues(alpha: 0.3),
                        onTap: () {
                          state.markBreakReminderShown();
                          Navigator.of(context).pushNamed(AppRoutes.calm);
                        },
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.spa_rounded,
                              color: AppColors.moduleCalmInk,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Great focus today! Time for a calm breathing break?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.moduleCalmInk,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: state.markBreakReminderShown,
                              child: const Text('Later'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Daily Streak & Adaptive Task Hero Banner (Fig 3.6)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: <Color>[Color(0xFF4C6EF5), Color(0xFF3B9A9C)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: <Widget>[
                                    _StatPill(
                                      icon: Icons.local_fire_department_rounded,
                                      text: '${child.streakCount}-day streak',
                                    ),
                                    _StatPill(
                                      icon: Icons.star_rounded,
                                      text: '${child.totalStars} stars',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  nextLesson != null
                                      ? 'Next: ${nextLesson.title}'
                                      : 'Daily Task',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Today: $todayLessons / $goal lessons',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFD166),
                                    foregroundColor: context.appTextPrimary,
                                    minimumSize: const Size(140, 44),
                                  ),
                                  onPressed: nextLesson == null
                                      ? null
                                      : () => Navigator.of(context).pushNamed(
                                            AppRoutes.learning,
                                            arguments: nextLesson,
                                          ),
                                  icon: const Icon(Icons.play_arrow_rounded),
                                  label: const Text('Start'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          PippoMascot(
                            size: 92,
                            happy: true,
                            animate: !reducedMotion,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Explore Modules',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.appTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.08,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = modules[index];
                    return CalmCard(
                      color: item.color,
                      borderColor: item.ink.withValues(alpha: 0.16),
                      semanticLabel: '${item.title}, ${item.subtitle}',
                      onTap: () {
                        state.tts.speak(item.title);
                        Navigator.of(context).pushNamed(item.route);
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(item.icon, color: item.ink, size: 28),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: item.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  item.subtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: item.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                  childCount: modules.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleTileData {
  const _ModuleTileData({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.ink,
    required this.icon,
    required this.route,
  });

  final String title;
  final String subtitle;
  final Color color;
  final Color ink;
  final IconData icon;
  final String route;
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: const Color(0xFFFFD166), size: 15),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
