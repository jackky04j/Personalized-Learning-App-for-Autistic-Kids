// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/pippo_mascot.dart';
import '../../data/repositories/app_state.dart';

/// Relaxation & Self-Soothing Corner (explicitly requested by guardians in
/// Report Section 3.7.3 #4: "A relaxation module for self-soothing or breaks").
class CalmBreakScreen extends StatefulWidget {
  const CalmBreakScreen({super.key});

  @override
  State<CalmBreakScreen> createState() => _CalmBreakScreenState();
}

class _CalmBreakScreenState extends State<CalmBreakScreen> {
  static const List<String> _phases = <String>[
    'Breathe In...',
    'Hold Gently...',
    'Breathe Out...',
  ];

  Timer? _timer;
  int _phaseIndex = 0;
  int _secondsLeft = 4;
  int _cyclesCompleted = 0;
  bool _running = false;
  bool _logged = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    setState(() {
      _running = true;
      _phaseIndex = 0;
      _secondsLeft = 4;
    });
    context.read<AppState>().tts.speak('Breathe in gently with Pippo.');

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_secondsLeft > 1) {
          _secondsLeft--;
        } else {
          _secondsLeft = 4;
          _phaseIndex = (_phaseIndex + 1) % _phases.length;
          if (_phaseIndex == 0) {
            _cyclesCompleted++;
            if (!_logged) {
              _logged = true;
              context.read<AppState>().recordAttempt(
                    itemKey: 'calm_breathing',
                    module: 'calm',
                    stage: 'calm',
                    stars: 5,
                    avgDeviationPx: 0,
                    coverageRatio: 1.0,
                  );
            }
          }
          context.read<AppState>().tts.speak(_phases[_phaseIndex]);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion =
        context.select<AppState, bool>((s) => s.sensory.reducedMotion);
    final expanding = _running && _phaseIndex != 2;
    final circleSize = reducedMotion ? 190.0 : (expanding ? 226.0 : 156.0);

    return Scaffold(
      backgroundColor: AppColors.moduleCalm,
      appBar: AppBar(
        backgroundColor: AppColors.moduleCalm,
        title: const Text('Calm Corner'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: <Widget>[
              const Text(
                'Take a peaceful pause with Pippo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.moduleCalmInk,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Calm cycles completed: $_cyclesCompleted',
                style: TextStyle(color: context.appTextSecondary),
              ),
              Expanded(
                child: Center(
                  child: AnimatedContainer(
                    duration:
                        Duration(milliseconds: reducedMotion ? 150 : 3200),
                    curve: Curves.easeInOut,
                    width: circleSize,
                    height: circleSize,
                    decoration: BoxDecoration(
                      color: const Color(0xFFB8D4F8).withValues(alpha: 0.75),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.moduleCalmInk.withValues(alpha: 0.25),
                        width: 3,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        PippoMascot(
                          size: 76,
                          happy: true,
                          animate: !reducedMotion && _running,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _running ? _phases[_phaseIndex] : 'Ready?',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.moduleCalmInk,
                          ),
                        ),
                        if (_running)
                          Text(
                            '$_secondsLeft',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: context.appPrimaryInk,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.moduleCalmInk,
                ),
                onPressed: _toggle,
                icon: Icon(_running ? Icons.pause_rounded : Icons.air_rounded),
                label: Text(
                    _running ? 'Pause Breathing' : 'Start 4-4-4 Breathing'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
