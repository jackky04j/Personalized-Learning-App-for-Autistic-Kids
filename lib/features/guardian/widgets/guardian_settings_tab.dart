// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils_x.dart';
import '../../../core/widgets/calm_card.dart';
import '../../../data/models/sensory_profile.dart';
import '../../../data/repositories/app_state.dart';

/// Guardian Dashboard — Child Profiles, Sensory Controls, Daily Schedules & Account.
class GuardianSettingsTab extends StatelessWidget {
  const GuardianSettingsTab({super.key});

  Future<void> _signOut(BuildContext context) async {
    await context.read<AppState>().signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (_) => false,
    );
  }

  Widget _buildSignOutButton(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.gentleError,
        side: const BorderSide(color: AppColors.gentleError),
      ),
      onPressed: () => _signOut(context),
      icon: const Icon(Icons.logout_rounded),
      label: const Text('Log Out'),
    );
  }

  Future<void> _showAddScheduleDialog(BuildContext context) async {
    final titleCtrl = TextEditingController(text: 'Evening Practice');
    String module = 'alphabets';
    TimeOfDay picked = const TimeOfDay(hour: 17, minute: 0);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Daily Reminder'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Routine Title'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: module,
                decoration: const InputDecoration(labelText: 'Focus Module'),
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem(
                      value: 'alphabets', child: Text('Alphabets')),
                  DropdownMenuItem(value: 'numbers', child: Text('Numbers')),
                  DropdownMenuItem(value: 'shapes', child: Text('Shapes')),
                  DropdownMenuItem(value: 'lines', child: Text('Lines')),
                  DropdownMenuItem(value: 'poems', child: Text('Poems')),
                  DropdownMenuItem(value: 'calm', child: Text('Calm Break')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => module = v);
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time_rounded),
                title: Text(DateUtilsX.formatTime(picked.hour, picked.minute)),
                trailing: const Text('Change'),
                onTap: () async {
                  final next = await showTimePicker(
                    context: ctx,
                    initialTime: picked,
                  );
                  if (next != null) setState(() => picked = next);
                },
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 44)),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && titleCtrl.text.trim().isNotEmpty && context.mounted) {
      await context.read<AppState>().saveSchedule(
            title: titleCtrl.text.trim(),
            module: module,
            hour: picked.hour,
            minute: picked.minute,
          );
    }
    titleCtrl.dispose();
  }

  Future<void> _showAddChildDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    int age = 5;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Child Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Child's Name"),
              ),
              const SizedBox(height: 12),
              Text('Age: $age years'),
              Slider(
                value: age.toDouble(),
                min: 5,
                max: 12,
                divisions: 7,
                onChanged: (v) => setState(() => age = v.round()),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 44)),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && nameCtrl.text.trim().isNotEmpty && context.mounted) {
      final state = context.read<AppState>();
      final color = AppColors.avatarOptions[
          state.children.length % AppColors.avatarOptions.length];
      await state.createChildProfile(
        name: nameCtrl.text.trim(),
        ageYears: age,
        avatarColorHex: AppColors.toHex(color),
      );
    }
    nameCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final child = state.activeChild;
    if (child == null) {
      return ListView(
        padding: const EdgeInsets.all(18),
        children: <Widget>[
          _buildSignOutButton(context),
        ],
      );
    }
    final sensory = child.sensoryProfile;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: <Widget>[
        _buildSignOutButton(context),
        const SizedBox(height: 14),

        // Multi-Child Profile Switcher (Paper IV.A)
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text(
                    'Child Profiles',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  TextButton.icon(
                    onPressed: () => _showAddChildDialog(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add'),
                  ),
                ],
              ),
              ...state.children.map((c) {
                final isCurrent = c.id == child.id;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppColors.fromHex(c.avatarColorHex),
                    child: Text(
                      c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  title: Text(
                    c.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('Age ${c.ageYears} • ${c.totalStars} stars'),
                  trailing: isCurrent
                      ? const Chip(label: Text('Active'))
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            TextButton(
                              onPressed: () => state.selectActiveChild(c.id),
                              child: const Text('Switch'),
                            ),
                            IconButton(
                              tooltip: 'Remove profile',
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.gentleError,
                              ),
                              onPressed: () => state.deleteChildProfile(c.id),
                            ),
                          ],
                        ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Sensory Controls
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Appearance',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(
                  state.isDarkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                ),
                title: Text(state.isDarkMode ? 'Dark theme' : 'Light theme'),
                subtitle: const Text('Choose a comfortable screen appearance'),
                value: state.isDarkMode,
                onChanged: state.setDarkMode,
              ),
              const Divider(),
              const Text(
                'Sensory & Learning Controls',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Audio & Voice Guidance'),
                value: sensory.audioEnabled,
                onChanged: (v) => state
                    .updateSensoryProfile(sensory.copyWith(audioEnabled: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reduced Motion (Calm Mode)'),
                value: sensory.reducedMotion,
                onChanged: (v) => state.updateSensoryProfile(
                  sensory.copyWith(reducedMotion: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('High-Contrast Borders'),
                value: sensory.highContrast,
                onChanged: (v) => state.updateSensoryProfile(
                  sensory.copyWith(highContrast: v),
                ),
              ),
              const Divider(),
              const Text(
                'Tracing Accuracy Mode',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<DifficultyMode>(
                initialValue: sensory.difficultyMode,
                items: DifficultyMode.values
                    .map(
                      (m) => DropdownMenuItem<DifficultyMode>(
                        value: m,
                        child: Text(m.label),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    state.updateSensoryProfile(
                      sensory.copyWith(difficultyMode: v),
                    );
                  }
                },
              ),
              const SizedBox(height: 14),
              Text(
                'Daily Lesson Goal: ${sensory.dailyGoalLessons} lessons',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Slider(
                value: sensory.dailyGoalLessons.toDouble(),
                min: 1,
                max: 15,
                divisions: 14,
                onChanged: (v) => state.updateSensoryProfile(
                  sensory.copyWith(dailyGoalLessons: v.round()),
                ),
              ),
              Text(
                'Screen-Time Break Reminder: ${sensory.sessionLimitMinutes} min',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Slider(
                value: sensory.sessionLimitMinutes.toDouble(),
                min: 5,
                max: 60,
                divisions: 11,
                onChanged: (v) => state.updateSensoryProfile(
                  sensory.copyWith(sessionLimitMinutes: v.round()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Daily Learning Schedules (Report 3.7.3 #2 & Paper V.III)
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text(
                    'Daily Schedule',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  TextButton.icon(
                    onPressed: () => _showAddScheduleDialog(context),
                    icon: const Icon(Icons.add_alarm_rounded, size: 18),
                    label: const Text('Add'),
                  ),
                ],
              ),
              if (state.schedules.isEmpty)
                Text(
                  'No routines scheduled yet. Add a gentle daily reminder to build consistency.',
                  style: TextStyle(color: context.appTextSecondary),
                )
              else
                ...state.schedules.map((s) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.alarm_rounded,
                      color: AppColors.primary,
                    ),
                    title: Text(s.title),
                    subtitle: Text(
                      '${DateUtilsX.formatTime(s.hour, s.minute)} • ${s.module}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Switch(
                          value: s.enabled,
                          onChanged: (v) => state.toggleSchedule(s, v),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => state.removeSchedule(s.id),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}
