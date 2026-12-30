// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/sensory_profile.dart';
import '../../data/repositories/app_state.dart';

/// Personalized Learning Initialization step (Report Sec. 3.3.1):
/// Captures the child's sensory sensitivities, voice comfort, motion preference,
/// and starting difficulty before entering the Home Hub.
class SensorySetupScreen extends StatefulWidget {
  const SensorySetupScreen({
    super.key,
    required this.childName,
    required this.ageYears,
    required this.avatarColorHex,
  });

  final String childName;
  final int ageYears;
  final String avatarColorHex;

  @override
  State<SensorySetupScreen> createState() => _SensorySetupScreenState();
}

class _SensorySetupScreenState extends State<SensorySetupScreen> {
  SensoryProfile _profile = const SensoryProfile();
  bool _saving = false;

  Future<void> _finish() async {
    setState(() => _saving = true);
    try {
      await context.read<AppState>().createChildProfile(
            name: widget.childName,
            ageYears: widget.ageYears,
            avatarColorHex: widget.avatarColorHex,
            sensoryProfile: _profile,
          );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (_) => false,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sensory Comfort')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Text(
              'Personalize for ${widget.childName}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'You can adjust any of these later inside the Guardian Dashboard.',
              style: TextStyle(color: context.appTextSecondary),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Voice & Audio Guidance'),
                      subtitle: const Text(
                          'Read letters, words, and gentle praise aloud'),
                      value: _profile.audioEnabled,
                      onChanged: (v) => setState(
                        () => _profile = _profile.copyWith(audioEnabled: v),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Reduced Motion (Calm Mode)'),
                      subtitle:
                          const Text('Pauses bouncy mascot & extra animations'),
                      value: _profile.reducedMotion,
                      onChanged: (v) => setState(
                        () => _profile = _profile.copyWith(reducedMotion: v),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('High-Contrast Outlines'),
                      subtitle:
                          const Text('Crisper borders for easier visual focus'),
                      value: _profile.highContrast,
                      onChanged: (v) => setState(
                        () => _profile = _profile.copyWith(highContrast: v),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Preferred Voice',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Female')),
                            selected: _profile.voiceGender == 'female',
                            selectedColor: context.appPrimarySoft,
                            onSelected: (_) => setState(
                              () => _profile =
                                  _profile.copyWith(voiceGender: 'female'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Male')),
                            selected: _profile.voiceGender == 'male',
                            selectedColor: context.appPrimarySoft,
                            onSelected: (_) => setState(
                              () => _profile =
                                  _profile.copyWith(voiceGender: 'male'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Tracing Difficulty',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RadioGroup<DifficultyMode>(
                      groupValue: _profile.difficultyMode,
                      onChanged: (v) {
                        if (v != null) {
                          setState(
                            () =>
                                _profile = _profile.copyWith(difficultyMode: v),
                          );
                        }
                      },
                      child: Column(
                        children: DifficultyMode.values.map((mode) {
                          return RadioListTile<DifficultyMode>(
                            contentPadding: EdgeInsets.zero,
                            value: mode,
                            title: Text(mode.label),
                            subtitle: Text(mode.description),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _saving ? null : _finish,
              icon: const Icon(Icons.check_rounded),
              label: Text(_saving ? 'Setting up...' : 'Start Learning!'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
