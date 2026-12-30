// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/pippo_mascot.dart';
import '../../../core/widgets/star_row.dart';
import '../../../data/models/learning_progress.dart';
import '../../../data/models/lesson_item.dart';
import '../../../data/repositories/app_state.dart';
import '../../../data/seed/curriculum_seed.dart';
import '../../../data/seed/reference_paths.dart';
import '../../../domain/tracing/tracing_evaluator.dart';
import 'widgets/match_stage_view.dart';
import 'widgets/recognize_stage_view.dart';
import 'widgets/tracing_canvas.dart';

/// Unified 4-Stage Learning Screen implementing the pyramid from Slide 4 & Paper Fig 5:
/// 1. Recognize & Audio → 2. Guided Trace → 3. Freehand Attempt → 4. Match & Associate.
class LearningStageScreen extends StatefulWidget {
  const LearningStageScreen({super.key, required this.item});

  final LessonItem item;

  @override
  State<LearningStageScreen> createState() => _LearningStageScreenState();
}

class _LearningStageScreenState extends State<LearningStageScreen> {
  int _stageIndex = 0; // 0: Recognize, 1: Guided, 2: Freehand, 3: Match
  bool _hintVisible = false;
  bool _guideDemoStopped = false;
  int _guideDemoReplayId = 0;
  final List<List<Offset>> _strokes = <List<Offset>>[];
  Size _canvasSize = const Size(300, 300);
  DateTime _stageStartedAt = DateTime.now();
  int _consecutiveLowStars = 0;

  late List<List<Offset>> _referenceStrokes;

  static const List<String> _stageLabels = <String>[
    'Listen',
    'Trace',
    'Write',
    'Match',
  ];

  @override
  void initState() {
    super.initState();
    _referenceStrokes = ReferencePaths.forKey(widget.item.key);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().tts.speak(widget.item.speakText);
    });
  }

  void _setStage(int index) {
    setState(() {
      _stageIndex = index;
      _hintVisible = false;
      _strokes.clear();
      _stageStartedAt = DateTime.now();
      if (index == 1) {
        _guideDemoStopped = false;
        _guideDemoReplayId++;
      }
    });
  }

  void _stopGuideDemo() {
    if (_guideDemoStopped || !mounted) return;
    setState(() => _guideDemoStopped = true);
  }

  void _replayGuideDemo() {
    setState(() {
      _guideDemoStopped = false;
      _guideDemoReplayId++;
      _strokes.clear();
    });
  }

  void _onStrokeStart(Offset p) {
    setState(() => _strokes.add(<Offset>[p]));
  }

  void _onStrokeUpdate(Offset p) {
    if (_strokes.isEmpty) return;
    final current = _strokes.last;
    // Debounce points < 3dp apart for compact memory & fast evaluation.
    if (current.isNotEmpty && (p - current.last).distance < 3.0) return;
    setState(() => current.add(p));
  }

  void _onStrokeEnd() {
    // Nothing extra needed; repaint already happened.
  }

  Future<void> _submitTrace({required bool isFreehand}) async {
    if (_strokes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Draw on the canvas first, then tap Submit!'),
        ),
      );
      return;
    }

    final state = context.read<AppState>();
    final result = TracingEvaluator.evaluate(
      userStrokes: _strokes,
      referenceStrokes: _referenceStrokes,
      canvasSize: _canvasSize,
      mode: state.sensory.difficultyMode,
      consecutiveLowStars: _consecutiveLowStars,
    );

    if (result.stars == 1) {
      _consecutiveLowStars++;
    } else {
      _consecutiveLowStars = 0;
    }

    final durationMs =
        DateTime.now().difference(_stageStartedAt).inMilliseconds;
    final newBadges = await state.recordAttempt(
      itemKey: widget.item.key,
      module: widget.item.module,
      stage: isFreehand ? 'freehand' : 'guidedTrace',
      stars: result.stars,
      avgDeviationPx: result.avgDeviationPx,
      coverageRatio: result.coverageRatio,
      durationMs: durationMs,
      stageBit: isFreehand ? StageBits.freehand : StageBits.guidedTrace,
    );

    state.tts.speak('${result.feedbackTitle} ${result.feedbackMessage}');
    if (!mounted) return;
    await _showResultSheet(
      result: result,
      newBadges: newBadges,
      nextLabel: isFreehand ? 'Next: Match Game' : 'Next: Freehand Write',
      onNext: () => _setStage(isFreehand ? 3 : 2),
    );
  }

  Future<void> _completeMatch(int stars) async {
    final state = context.read<AppState>();
    final durationMs =
        DateTime.now().difference(_stageStartedAt).inMilliseconds;
    final newBadges = await state.recordAttempt(
      itemKey: widget.item.key,
      module: widget.item.module,
      stage: 'match',
      stars: stars,
      avgDeviationPx: 0,
      coverageRatio: 1.0,
      durationMs: durationMs,
      stageBit: StageBits.match,
    );

    if (!mounted) return;
    final result = TracingEvaluationResult(
      stars: stars,
      avgDeviationPx: 0,
      coverageRatio: 1.0,
      feedbackTitle: stars >= 4
          ? 'Super Match!'
          : (stars == 3 ? 'Amazing Match!' : 'Well Done!'),
      feedbackMessage: 'You finished all 4 stages of ${widget.item.title}!',
      accuracyPercent: stars * 33 + 1,
    );
    await _showResultSheet(
      result: result,
      newBadges: newBadges,
      nextLabel: 'Back to List',
      onNext: () => Navigator.of(context).pop(),
    );
  }

  Future<void> _showResultSheet({
    required TracingEvaluationResult result,
    required List<String> newBadges,
    required String nextLabel,
    required VoidCallback onNext,
  }) async {
    final reducedMotion = context.read<AppState>().sensory.reducedMotion;
    final badgeTitles = newBadges
        .map((id) => CurriculumSeed.badges
            .firstWhere((b) => b.id == id,
                orElse: () => CurriculumSeed.badges.first)
            .title)
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.appSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              PippoMascot(
                size: 76,
                happy: result.stars >= 2,
                animate: !reducedMotion,
              ),
              const SizedBox(height: 8),
              StarRow(stars: result.stars, size: 38),
              const SizedBox(height: 8),
              Text(
                result.feedbackTitle,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: context.appPrimaryInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                result.feedbackMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: context.appTextSecondary,
                ),
              ),
              if (result.avgDeviationPx > 0) ...<Widget>[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: context.appSurfaceMuted,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Accuracy: ${result.accuracyPercent}%  •  Avg deviation: ${result.avgDeviationPx} px  •  Coverage: ${(result.coverageRatio * 100).round()}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.appTextSecondary,
                    ),
                  ),
                ),
              ],
              if (badgeTitles.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.moduleGames,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'New Badge Unlocked: ${badgeTitles.join(', ')}!',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.moduleGamesInk,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        setState(() => _strokes.clear());
                      },
                      child: const Text('Try Again'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        onNext();
                      },
                      child: Text(nextLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final prog = state.progressFor(widget.item.key);
    final isFreehand = _stageIndex == 2;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item.title),
        actions: <Widget>[
          IconButton(
            tooltip: 'Hear Instructions',
            icon: const Icon(Icons.volume_up_rounded),
            onPressed: () => state.tts.speak(widget.item.speakText),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // 4-Stage Pyramid Stepper
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Row(
                children: List<Widget>.generate(_stageLabels.length, (i) {
                  final active = i == _stageIndex;
                  final bit = 1 << i;
                  final done = prog?.hasStage(bit) ?? false;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _setStage(i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primary
                                : (done
                                    ? AppColors.successSoft
                                    : context.appSurfaceMuted),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              if (done && !active)
                                const Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: AppColors.success,
                                ),
                              Text(
                                _stageLabels[i],
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: active
                                      ? Colors.white
                                      : (done
                                          ? AppColors.success
                                          : context.appTextSecondary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // Stage Body
            Expanded(
              child: _buildStageBody(state, isFreehand),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageBody(AppState state, bool isFreehand) {
    if (_stageIndex == 0) {
      return RecognizeStageView(
        item: widget.item,
        onSpeak: () => state.tts.speak(widget.item.speakText),
        onContinue: () async {
          await state.recordAttempt(
            itemKey: widget.item.key,
            module: widget.item.module,
            stage: 'recognize',
            stars: 1,
            avgDeviationPx: 0,
            coverageRatio: 1.0,
            stageBit: StageBits.recognize,
          );
          _setStage(1);
        },
      );
    }

    if (_stageIndex == 3) {
      return MatchStageView(
        item: widget.item,
        onSpeak: (text) => state.tts.speak(text),
        onCompleted: _completeMatch,
      );
    }

    // Stages 1 (Guided Trace) and 2 (Freehand Write)
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color:
                  isFreehand ? AppColors.moduleLines : context.appPrimarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  isFreehand ? Icons.edit_rounded : Icons.touch_app_rounded,
                  size: 20,
                  color: isFreehand
                      ? AppColors.moduleLinesInk
                      : context.appPrimaryInk,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isFreehand
                        ? 'Try writing "${widget.item.title}" by yourself!'
                        : 'Watch Pippo trace it, then follow the numbered dots.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isFreehand
                          ? AppColors.moduleLinesInk
                          : context.appPrimaryInk,
                    ),
                  ),
                ),
                if (isFreehand)
                  TextButton(
                    onPressed: () =>
                        setState(() => _hintVisible = !_hintVisible),
                    child: Text(_hintVisible ? 'Hide' : 'Hint'),
                  )
                else
                  IconButton(
                    tooltip: 'Watch Pippo draw it again',
                    onPressed: _replayGuideDemo,
                    icon: const Icon(Icons.replay_rounded),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TracingCanvas(
              referenceStrokes: _referenceStrokes,
              userStrokes: _strokes,
              showGuide: !isFreehand || _hintVisible,
              animateGuide: _stageIndex == 1 && !_guideDemoStopped,
              demoReplayId: _guideDemoReplayId,
              onGuideInteractionStart: _stopGuideDemo,
              strokeColor: state.sensory.highContrast
                  ? context.appPrimaryInk
                  : AppColors.primary,
              onStrokeStart: _onStrokeStart,
              onStrokeUpdate: _onStrokeUpdate,
              onStrokeEnd: _onStrokeEnd,
              onSizeKnown: (sz) => _canvasSize = sz,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _strokes.clear()),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => _submitTrace(isFreehand: isFreehand),
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text('Submit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
