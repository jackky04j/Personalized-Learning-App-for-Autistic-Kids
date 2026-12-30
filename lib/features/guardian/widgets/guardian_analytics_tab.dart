// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_metadata.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils_x.dart';
import '../../../core/widgets/calm_card.dart';
import '../../../core/widgets/star_row.dart';
import '../../../data/repositories/app_state.dart';
import '../../../data/seed/curriculum_seed.dart';
import '../../../domain/adaptive/adaptive_engine.dart';
import 'module_progress_chart.dart';

/// Guardian Dashboard — Analytics, Insights & Report Export Tab.
class GuardianAnalyticsTab extends StatelessWidget {
  const GuardianAnalyticsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final child = state.activeChild;
    if (child == null) return const SizedBox.shrink();

    final supportItems = AdaptiveEngine.itemsNeedingSupport(state.progressMap);
    final tracingAttempts =
        state.recentAttempts.where((a) => a.avgDeviationPx > 0).toList();
    final avgDev = tracingAttempts.isEmpty
        ? 0.0
        : tracingAttempts.fold<double>(0, (s, a) => s + a.avgDeviationPx) /
            tracingAttempts.length;

    final chartData = <ModuleBarDatum>[
      ModuleBarDatum(
        label: 'Alphabets',
        completed: state.completedCountForModule('alphabets'),
        total: CurriculumSeed.alphabets.length,
        color: AppColors.moduleAlphabetsInk,
      ),
      ModuleBarDatum(
        label: 'Numbers',
        completed: state.completedCountForModule('numbers'),
        total: CurriculumSeed.numbers.length,
        color: AppColors.moduleNumbersInk,
      ),
      ModuleBarDatum(
        label: 'Shapes',
        completed: state.completedCountForModule('shapes'),
        total: CurriculumSeed.shapes.length,
        color: AppColors.moduleShapesInk,
      ),
      ModuleBarDatum(
        label: 'Lines',
        completed: state.completedCountForModule('lines'),
        total: CurriculumSeed.lines.length,
        color: AppColors.moduleLinesInk,
      ),
      ModuleBarDatum(
        label: 'Poems',
        completed: state.completedCountForModule('poems'),
        total: CurriculumSeed.poems.length,
        color: AppColors.modulePoemsInk,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(18),
      children: <Widget>[
        // Sync status chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: state.isCloudConnected
                ? AppColors.successSoft
                : context.appSurfaceMuted,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                state.isCloudConnected
                    ? Icons.cloud_done_rounded
                    : Icons.storage_rounded,
                size: 18,
                color: state.isCloudConnected
                    ? AppColors.success
                    : context.appTextSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.syncStatus,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: state.isCloudConnected
                        ? AppColors.success
                        : context.appTextSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // KPI Grid
        Row(
          children: <Widget>[
            Expanded(
              child: _KpiTile(
                label: 'Total Stars',
                value: '${child.totalStars}',
                icon: Icons.star_rounded,
                color: AppColors.goldStar,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiTile(
                label: 'Streak',
                value: '${child.streakCount}d',
                icon: Icons.local_fire_department_rounded,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiTile(
                label: 'Today Time',
                value: DateUtilsX.formatMinutesSeconds(state.totalTodaySeconds),
                icon: Icons.timer_rounded,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Module Progress Chart
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Curriculum Mastery',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              if (tracingAttempts.isNotEmpty) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  'Avg tracing deviation: ${avgDev.toStringAsFixed(1)} px (lower is closer to ideal path)',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.appTextSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              ModuleProgressChart(data: chartData),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Adaptive Support Suggestions
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Needs Gentle Support',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              if (supportItems.isEmpty)
                Text(
                  'No struggling items flagged yet! Pippo will surface suggestions here as your child practices.',
                  style: TextStyle(color: context.appTextSecondary),
                )
              else
                ...supportItems.map((prog) {
                  final lesson = CurriculumSeed.findByKey(prog.itemKey);
                  final pinned = child.assignedTaskKeys.contains(prog.itemKey);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(lesson?.title ?? prog.itemKey),
                    subtitle: Text(
                      '${prog.attemptsCount} tries • Best ${prog.bestAccuracyPx.toStringAsFixed(1)} px',
                    ),
                    trailing: TextButton(
                      onPressed: () => state.toggleAssignedTask(prog.itemKey),
                      child: Text(pinned ? 'Pinned' : 'Pin Task'),
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Recent Activity Log
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Recent Activity',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              if (state.recentAttempts.isEmpty)
                Text(
                  'Completed activities will appear here in real time.',
                  style: TextStyle(color: context.appTextSecondary),
                )
              else
                ...state.recentAttempts.take(8).map((att) {
                  final lesson = CurriculumSeed.findByKey(att.itemKey);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                '${lesson?.title ?? att.itemKey} (${att.stage})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                att.avgDeviationPx > 0
                                    ? 'Deviation ${att.avgDeviationPx} px • Coverage ${(att.coverageRatio * 100).round()}%'
                                    : 'Completed',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.appTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StarRow(stars: att.stars, size: 16),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Export JSON Summary
        OutlinedButton.icon(
          onPressed: () async {
            final report = await state.exportActiveChildReport();
            final jsonText = const JsonEncoder.withIndent('  ').convert(report);
            await Clipboard.setData(ClipboardData(text: jsonText));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Progress report JSON copied to clipboard!'),
                ),
              );
            }
          },
          icon: const Icon(Icons.download_rounded),
          label: const Text('Copy Progress Report (JSON)'),
        ),
        const SizedBox(height: 16),

        // Clinical disclaimer
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.appSurfaceMuted,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                AppMetadata.clinicalDisclaimer,
                style: TextStyle(fontSize: 12, color: context.appTextSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CalmCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: <Widget>[
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: context.appTextPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: context.appTextSecondary),
          ),
        ],
      ),
    );
  }
}
