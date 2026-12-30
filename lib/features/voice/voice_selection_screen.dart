// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/sensory_profile.dart';
import '../../data/repositories/app_state.dart';

/// Voice Preference screen faithfully matching Report Fig 3.10:
/// Select Female / Male voice, fine-tune speaking rate, pitch & volume,
/// preview live, and persist directly to SQLite + Firestore.
class VoiceSelectionScreen extends StatefulWidget {
  const VoiceSelectionScreen({super.key});

  @override
  State<VoiceSelectionScreen> createState() => _VoiceSelectionScreenState();
}

class _VoiceSelectionScreenState extends State<VoiceSelectionScreen> {
  late SensoryProfile _draft;

  @override
  void initState() {
    super.initState();
    _draft = context.read<AppState>().sensory;
  }

  Future<void> _preview(String gender) async {
    final tts = context.read<AppState>().tts;
    final temp = _draft.copyWith(voiceGender: gender, audioEnabled: true);
    await tts.applyProfile(temp);
    await tts.speak(
      'Hello! I am your ${gender == 'male' ? 'friendly male' : 'friendly female'} learning guide.',
      force: true,
    );
  }

  Future<void> _save() async {
    await context.read<AppState>().updateSensoryProfile(_draft);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voice preference saved!')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select a Voice')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            const Text(
              'Choose your preferred voice',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            _VoiceOptionCard(
              title: 'Female',
              subtitle: 'Warm and gentle guiding voice',
              selected: _draft.voiceGender == 'female',
              onTap: () => setState(
                () => _draft = _draft.copyWith(voiceGender: 'female'),
              ),
              onPreview: () => _preview('female'),
            ),
            const SizedBox(height: 12),
            _VoiceOptionCard(
              title: 'Male',
              subtitle: 'Calm and clear guiding voice',
              selected: _draft.voiceGender == 'male',
              onTap: () => setState(
                () => _draft = _draft.copyWith(voiceGender: 'male'),
              ),
              onPreview: () => _preview('male'),
            ),
            const SizedBox(height: 22),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Enable Audio Feedback'),
                      value: _draft.audioEnabled,
                      onChanged: (v) => setState(
                        () => _draft = _draft.copyWith(audioEnabled: v),
                      ),
                    ),
                    const Divider(),
                    Text(
                      'Speaking Speed (${(_draft.speechRate * 100).round()}%)',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Slider(
                      value: _draft.speechRate,
                      min: 0.25,
                      max: 0.75,
                      onChanged: (v) => setState(
                        () => _draft = _draft.copyWith(speechRate: v),
                      ),
                    ),
                    Text(
                      'Volume (${(_draft.volume * 100).round()}%)',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Slider(
                      value: _draft.volume,
                      min: 0.1,
                      max: 1.0,
                      onChanged: (v) => setState(
                        () => _draft = _draft.copyWith(volume: v),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Save Voice Preference'),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceOptionCard extends StatelessWidget {
  const _VoiceOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    required this.onPreview,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.moduleVoices : context.appSurface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.moduleVoicesInk : context.appBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color:
                    selected ? AppColors.moduleVoicesInk : context.appTextMuted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: context.appTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Preview voice',
                onPressed: onPreview,
                icon: const Icon(Icons.volume_up_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
