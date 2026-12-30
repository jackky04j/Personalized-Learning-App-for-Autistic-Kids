// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/calm_card.dart';
import '../../core/widgets/star_row.dart';
import '../../data/models/lesson_item.dart';
import '../../data/models/learning_progress.dart';
import '../../data/repositories/app_state.dart';
import '../../data/seed/curriculum_seed.dart';
import '../../domain/audio/poem_line_matcher.dart';

/// Poems list & interactive rhyme reader matching Report Fig 3.9
/// (includes Johny Johny Yes Papa, Humpty Dumpty + 3 gentle bonus rhymes).
class PoemsListScreen extends StatelessWidget {
  const PoemsListScreen({super.key});

  IconData _iconFor(String name) {
    switch (name) {
      case 'star':
        return Icons.star_rounded;
      case 'cloud':
        return Icons.cloud_rounded;
      case 'egg':
        return Icons.egg_rounded;
      case 'music':
        return Icons.music_note_rounded;
      default:
        return Icons.child_care_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Poems')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(18),
          itemCount: CurriculumSeed.poems.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final poem = CurriculumSeed.poems[index];
            final stars = state.progressFor(poem.key)?.bestStars ?? 0;

            return CalmCard(
              color: AppColors
                  .rowPastels[(index + 3) % AppColors.rowPastels.length],
              borderColor: AppColors.modulePoemsInk.withValues(alpha: 0.14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _PoemReaderScreen(poem: poem),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      _iconFor(poem.iconName),
                      color: AppColors.modulePoemsInk,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          poem.title,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: context.appTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          poem.summary,
                          style: TextStyle(
                            fontSize: 13,
                            color: context.appTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      const Icon(
                        Icons.play_circle_fill_rounded,
                        color: AppColors.modulePoemsInk,
                        size: 32,
                      ),
                      if (stars > 0) StarRow(stars: stars, size: 14),
                    ],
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

class _PoemReaderScreen extends StatefulWidget {
  const _PoemReaderScreen({required this.poem});

  final PoemItem poem;

  @override
  State<_PoemReaderScreen> createState() => _PoemReaderScreenState();
}

class _PoemReaderScreenState extends State<_PoemReaderScreen> {
  int _activeLine = 0;
  bool _finishing = false;
  bool _finished = false;
  bool _movingLines = false;
  bool _listening = false;
  bool _recognitionReady = false;
  bool _acceptedCurrentLine = false;
  int _lineGeneration = 0;
  String? _recognizedWords;
  String _voiceStatus = 'Pippo will say a line, then it is your turn.';
  late final AppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = context.read<AppState>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_guideAndListen());
    });
  }

  @override
  void dispose() {
    _lineGeneration++;
    unawaited(_appState.speechRecognition.stop());
    unawaited(_appState.tts.stop());
    super.dispose();
  }

  Future<void> _guideAndListen() async {
    if (_movingLines || _finishing || _finished) return;
    final generation = ++_lineGeneration;
    final line = widget.poem.lines[_activeLine];
    setState(() {
      _listening = false;
      _recognitionReady = false;
      _acceptedCurrentLine = false;
      _recognizedWords = null;
      _voiceStatus = 'Getting ready to listen...';
    });

    try {
      await _appState.speechRecognition.stop();
      await _appState.tts.stop();
      final available = await _appState.speechRecognition.initialize(
        onStatus: (status) {
          if (!mounted || generation != _lineGeneration) return;
          if (status == 'listening') {
            setState(() {
              _listening = true;
              _voiceStatus = 'Your turn. Say the line out loud.';
            });
          } else if ((status == 'notListening' || status == 'done') &&
              _listening) {
            setState(() {
              _listening = false;
              if (_recognizedWords == null && !_acceptedCurrentLine) {
                _voiceStatus =
                    'I did not catch that. Try saying the line again.';
              }
            });
          }
        },
        onError: (error) {
          if (!mounted || generation != _lineGeneration) return;
          setState(() {
            _listening = false;
            _voiceStatus = 'Speech recognition error: $error';
          });
        },
      );
      if (!mounted || generation != _lineGeneration) return;

      setState(() {
        _recognitionReady = available;
        _voiceStatus = available
            ? 'Listen to Pippo, then say the line out loud.'
            : 'Microphone or speech recognition is unavailable. Check permission and try again.';
      });
      await _appState.tts.speakInIndianEnglishAndWait(line);
      if (!mounted || generation != _lineGeneration) return;
      if (!available) return;

      setState(() {
        _voiceStatus = 'Your turn. Say the line out loud.';
      });
      await _appState.speechRecognition.listen(
        onResult: (words, isFinal) {
          if (!mounted || generation != _lineGeneration || !isFinal) return;
          unawaited(_handleRecognizedLine(words, generation));
        },
      );
      if (!mounted || generation != _lineGeneration) return;
      if (_appState.speechRecognition.isListening) {
        setState(() => _listening = true);
      }
    } catch (error) {
      if (!mounted || generation != _lineGeneration) return;
      setState(() {
        _listening = false;
        _voiceStatus = 'Could not start speech recognition: $error';
      });
    }
  }

  Future<void> _handleRecognizedLine(String words, int generation) async {
    if (_acceptedCurrentLine || generation != _lineGeneration) return;
    if (!matchesPoemLine(widget.poem.lines[_activeLine], words)) {
      setState(() {
        _listening = false;
        _recognizedWords = words;
        _voiceStatus = 'Not quite yet. Try saying the line again.';
      });
      return;
    }

    _acceptedCurrentLine = true;
    setState(() {
      _listening = false;
      _recognizedWords = words;
      _voiceStatus = 'That is it! Moving to the next line...';
    });
    await _moveToNextLine();
  }

  Future<void> _moveToNextLine() async {
    if (_movingLines || _finishing || _finished) return;
    _lineGeneration++;
    setState(() => _movingLines = true);
    await _appState.speechRecognition.stop();
    await _appState.tts.stop();
    if (!mounted) return;
    if (_activeLine + 1 < widget.poem.lines.length) {
      setState(() {
        _activeLine++;
        _movingLines = false;
      });
      unawaited(_guideAndListen());
      return;
    }

    setState(() {
      _movingLines = false;
      _finishing = true;
    });
    await _appState.recordAttempt(
      itemKey: widget.poem.key,
      module: 'poems',
      stage: 'poem',
      stars: 5,
      avgDeviationPx: 0,
      coverageRatio: 1.0,
      stageBit: StageBits.recognize,
    );
    if (!mounted) return;
    setState(() {
      _finishing = false;
      _finished = true;
      _voiceStatus = 'You read every line. Lovely reading together!';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Lovely reading together! You earned 5 stars!')),
    );
  }

  Future<void> _moveToPreviousLine() async {
    if (_movingLines || _activeLine == 0 || _finished) return;
    _lineGeneration++;
    setState(() => _movingLines = true);
    await _appState.speechRecognition.stop();
    await _appState.tts.stop();
    if (!mounted) return;
    setState(() {
      _activeLine--;
      _movingLines = false;
    });
    unawaited(_guideAndListen());
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final line = widget.poem.lines[_activeLine];
    return Scaffold(
      appBar: AppBar(title: Text(widget.poem.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            children: <Widget>[
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Icon(
                          Icons.music_note_rounded,
                          size: 34,
                          color: AppColors.modulePoemsInk,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Line ${_activeLine + 1} of ${widget.poem.lines.length}',
                          style: TextStyle(
                            color: context.appTextSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: LinearProgressIndicator(
                            minHeight: 8,
                            value: (_activeLine + 1) / widget.poem.lines.length,
                            backgroundColor: context.appSurfaceMuted,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.modulePoemsInk,
                            ),
                          ),
                        ),
                        const SizedBox(height: 26),
                        AnimatedSwitcher(
                          duration: Duration(
                            milliseconds: reducedMotion ? 0 : 220,
                          ),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.04),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                          child: Container(
                            key: ValueKey<int>(_activeLine),
                            width: double.infinity,
                            constraints: const BoxConstraints(minHeight: 190),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: AppColors.modulePoems,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: AppColors.modulePoemsInk,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              line,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 28,
                                height: 1.35,
                                fontWeight: FontWeight.w800,
                                color: AppColors.modulePoemsInk,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          _voiceStatus,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: context.appTextSecondary,
                            fontSize: 15,
                          ),
                        ),
                        if (_recognizedWords case final words?) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            'I heard: $words',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.appTextSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                children: <Widget>[
                  if (_activeLine > 0 && !_finished) ...<Widget>[
                    IconButton.filledTonal(
                      tooltip: 'Previous line',
                      onPressed: _movingLines || _finishing
                          ? null
                          : _moveToPreviousLine,
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _finished || _finishing || _movingLines
                          ? null
                          : _guideAndListen,
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('Hear again'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.modulePoemsInk,
                      ),
                      onPressed: _movingLines || _finishing
                          ? null
                          : _finished
                              ? () => Navigator.of(context).pop()
                              : _listening
                                  ? null
                                  : _guideAndListen,
                      icon: Icon(
                        _finished
                            ? Icons.check_rounded
                            : _listening
                                ? Icons.hearing_rounded
                                : Icons.mic_rounded,
                      ),
                      label: Text(
                        _finished
                            ? 'Done'
                            : _listening
                                ? 'Listening...'
                                : _recognitionReady
                                    ? 'Try again'
                                    : 'Enable microphone',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
