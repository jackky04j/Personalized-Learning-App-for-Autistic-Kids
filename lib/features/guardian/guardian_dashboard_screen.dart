// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'widgets/guardian_analytics_tab.dart';
import 'widgets/guardian_settings_tab.dart';

/// Parent-gated Guardian / Educator Dashboard combining Progress Analytics,
/// Adaptive Support Alerts, Sensory Controls, Multi-Child Management & Schedules.
class GuardianDashboardScreen extends StatelessWidget {
  const GuardianDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Guardian Dashboard'),
          bottom: TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: context.appTextSecondary,
            indicatorColor: AppColors.primary,
            tabs: const <Widget>[
              Tab(icon: Icon(Icons.insights_rounded), text: 'Progress'),
              Tab(icon: Icon(Icons.tune_rounded), text: 'Settings & Routine'),
            ],
          ),
        ),
        body: const TabBarView(
          children: <Widget>[
            GuardianAnalyticsTab(),
            GuardianSettingsTab(),
          ],
        ),
      ),
    );
  }
}
