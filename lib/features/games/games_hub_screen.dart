// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/star_rating.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/calm_card.dart';
import '../../data/models/learning_progress.dart';
import '../../data/models/lesson_item.dart';
import '../../data/repositories/app_state.dart';
import '../../data/seed/curriculum_seed.dart';
import '../../domain/adaptive/adaptive_engine.dart';

/// Cognitive Games & Colors Hub implementing Technical Paper Sections III.C,
/// IV.C & V.III (Color Recognition + Adaptive Memory Card Matching + Word Match).
class GamesHubScreen extends StatelessWidget {
  const GamesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pairCount = AdaptiveEngine.recommendedMemoryPairs(state.progressMap);

    return Scaffold(
      appBar: AppBar(title: const Text('Games & Colors')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            CalmCard(
              color: AppColors.moduleGames,
              borderColor: AppColors.moduleGamesInk.withValues(alpha: 0.2),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const _ColorMatchGame(),
                ),
              ),
              child: const _GameRow(
                icon: Icons.palette_rounded,
                ink: AppColors.moduleGamesInk,
                title: 'Color Recognition',
                subtitle: 'Find calm colors like Red, Blue, Green, and Yellow',
              ),
            ),
            const SizedBox(height: 14),
            CalmCard(
              color: AppColors.moduleShapes,
              borderColor: AppColors.moduleShapesInk.withValues(alpha: 0.2),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _MemoryMatchGame(pairCount: pairCount),
                ),
              ),
              child: _GameRow(
                icon: Icons.grid_view_rounded,
                ink: AppColors.moduleShapesInk,
                title: 'Memory Card Match',
                subtitle: 'Adaptive level: $pairCount gentle pairs',
              ),
            ),
            const SizedBox(height: 14),
            CalmCard(
              color: AppColors.moduleAlphabets,
              borderColor: AppColors.moduleAlphabetsInk.withValues(alpha: 0.2),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const _WordAssociationGame(),
                ),
              ),
              child: const _GameRow(
                icon: Icons.spellcheck_rounded,
                ink: AppColors.moduleAlphabetsInk,
                title: 'Letter & Word Match',
                subtitle: 'Connect letters with familiar words (A → Apple)',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameRow extends StatelessWidget {
  const _GameRow({
    required this.icon,
    required this.ink,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color ink;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: ink, size: 30),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const SizedBox(height: 4),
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
        Icon(Icons.arrow_forward_ios_rounded, color: ink, size: 18),
      ],
    );
  }
}

class _ColorMatchGame extends StatefulWidget {
  const _ColorMatchGame();

  @override
  State<_ColorMatchGame> createState() => _ColorMatchGameState();
}

class _ColorMatchGameState extends State<_ColorMatchGame> {
  int _round = 0;
  int _wrong = 0;
  String? _picked;
  late List<int> _order;

  @override
  void initState() {
    super.initState();
    _order = List<int>.generate(CurriculumSeed.colors.length, (i) => i)
      ..shuffle();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakTarget());
  }

  void _speakTarget() {
    final target = CurriculumSeed.colors[_order[_round]];
    context.read<AppState>().tts.speak('Tap the color ${target.name}');
  }

  Future<void> _select(String key) async {
    final target = CurriculumSeed.colors[_order[_round]];
    setState(() => _picked = key);
    final state = context.read<AppState>();
    if (key == target.key) {
      state.tts.speak('Yes! That is ${target.name}, like ${target.example}!');
      await state.recordAttempt(
        itemKey: target.key,
        module: 'colors',
        stage: 'match',
        stars: StarRating.forErrors(_wrong),
        avgDeviationPx: 0,
        coverageRatio: 1.0,
        stageBit: StageBits.match,
      );
      if (!mounted) return;
      if (_round + 1 >= _order.length) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All colors matched! Great job!')),
        );
        Navigator.of(context).pop();
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 550));
      if (!mounted) return;
      setState(() {
        _round++;
        _wrong = 0;
        _picked = null;
      });
      _speakTarget();
    } else {
      _wrong++;
      state.tts.speak('Try again! Look for ${target.name}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final target = CurriculumSeed.colors[_order[_round]];
    return Scaffold(
      appBar: AppBar(
        title: Text('Colors (${_round + 1}/${_order.length})'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: <Widget>[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: context.appSurface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: context.appBorder),
                ),
                child: Text(
                  'Tap ${target.name}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: context.appPrimaryInk,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                  ),
                  itemCount: CurriculumSeed.colors.length,
                  itemBuilder: (context, index) {
                    final item = CurriculumSeed.colors[index];
                    final isHit = _picked == item.key && item.key == target.key;
                    return GestureDetector(
                      onTap: () => _select(item.key),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.fromHex(item.colorHex),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color:
                                isHit ? context.appTextPrimary : Colors.white,
                            width: isHit ? 4 : 2,
                          ),
                        ),
                        child: Center(
                          child: isHit
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 48,
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemoryMatchGame extends StatefulWidget {
  const _MemoryMatchGame({required this.pairCount});

  final int pairCount;

  @override
  State<_MemoryMatchGame> createState() => _MemoryMatchGameState();
}

class _MemoryMatchGameState extends State<_MemoryMatchGame> {
  static const List<IconData> _icons = <IconData>[
    Icons.star_rounded,
    Icons.favorite_rounded,
    Icons.pets_rounded,
    Icons.wb_sunny_rounded,
    Icons.local_florist_rounded,
    Icons.music_note_rounded,
  ];

  late List<int> _cards;
  final Set<int> _matched = <int>{};
  int? _firstIndex;
  int? _secondIndex;
  bool _locking = false;
  int _moves = 0;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  void _setup() {
    final ids = List<int>.generate(widget.pairCount, (i) => i);
    _cards = <int>[...ids, ...ids]..shuffle(Random());
    _matched.clear();
    _firstIndex = null;
    _secondIndex = null;
    _moves = 0;
  }

  Future<void> _tapCard(int idx) async {
    if (_locking || _matched.contains(idx) || idx == _firstIndex) return;
    setState(() {
      if (_firstIndex == null) {
        _firstIndex = idx;
      } else {
        _secondIndex = idx;
        _moves++;
      }
    });

    if (_firstIndex != null && _secondIndex != null) {
      final a = _firstIndex!;
      final b = _secondIndex!;
      if (_cards[a] == _cards[b]) {
        setState(() {
          _matched.add(a);
          _matched.add(b);
          _firstIndex = null;
          _secondIndex = null;
        });
        context.read<AppState>().tts.speak('Matched!');
        if (_matched.length == _cards.length) {
          final extraMoves =
              (_moves - widget.pairCount).clamp(0, widget.pairCount * 2);
          final stars = StarRating.forErrors(extraMoves);
          await context.read<AppState>().recordAttempt(
                itemKey: 'game_memory_${widget.pairCount}',
                module: 'games',
                stage: 'memory',
                stars: stars,
                avgDeviationPx: 0,
                coverageRatio: 1.0,
                stageBit: StageBits.match,
              );
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('All pairs matched in $_moves moves!')),
          );
        }
      } else {
        _locking = true;
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!mounted) return;
        setState(() {
          _firstIndex = null;
          _secondIndex = null;
          _locking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cols = widget.pairCount <= 2 ? 2 : (widget.pairCount == 4 ? 2 : 3);
    return Scaffold(
      appBar: AppBar(
        title: Text('Memory Match ($_moves moves)'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Restart',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => setState(_setup),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.95,
            ),
            itemCount: _cards.length,
            itemBuilder: (context, idx) {
              final revealed = _matched.contains(idx) ||
                  idx == _firstIndex ||
                  idx == _secondIndex;
              final pairId = _cards[idx];
              return GestureDetector(
                onTap: () => _tapCard(idx),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    color: revealed
                        ? AppColors
                            .rowPastels[pairId % AppColors.rowPastels.length]
                        : AppColors.primary,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: _matched.contains(idx)
                          ? AppColors.success
                          : Colors.white,
                      width: 2.5,
                    ),
                  ),
                  child: Center(
                    child: revealed
                        ? Icon(
                            _icons[pairId % _icons.length],
                            size: 46,
                            color: context.appPrimaryInk,
                          )
                        : const Icon(
                            Icons.question_mark_rounded,
                            size: 38,
                            color: Colors.white70,
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WordAssociationGame extends StatefulWidget {
  const _WordAssociationGame();

  @override
  State<_WordAssociationGame> createState() => _WordAssociationGameState();
}

class _WordAssociationGameState extends State<_WordAssociationGame> {
  final _rng = Random();
  late List<int> _questions;
  int _index = 0;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _questions = List<int>.generate(CurriculumSeed.alphabets.length, (i) => i)
      ..shuffle(_rng);
    _questions = _questions.take(5).toList();
  }

  Future<void> _answer(String pickedKey) async {
    final target = CurriculumSeed.alphabets[_questions[_index]];
    final state = context.read<AppState>();
    if (pickedKey == target.key) {
      _score++;
      state.tts.speak('Yes! ${target.symbol} is for ${target.wordPrimary}!');
    } else {
      state.tts.speak('${target.wordPrimary} starts with ${target.symbol}.');
    }

    if (_index + 1 >= _questions.length) {
      final stars = StarRating.forCorrectAnswers(_score, _questions.length);
      await state.recordAttempt(
        itemKey: 'game_word_match',
        module: 'games',
        stage: 'match',
        stars: stars,
        avgDeviationPx: 0,
        coverageRatio: 1.0,
        stageBit: StageBits.match,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You scored $_score / ${_questions.length}!')),
      );
      Navigator.of(context).pop();
      return;
    }
    setState(() => _index++);
  }

  @override
  Widget build(BuildContext context) {
    final target = CurriculumSeed.alphabets[_questions[_index]];
    final distractors = CurriculumSeed.alphabets
        .where((e) => e.key != target.key)
        .toList()
      ..shuffle(Random(target.key.hashCode + _index));
    final options = <LessonItem>[target, ...distractors.take(3)]..shuffle();

    return Scaffold(
      appBar: AppBar(
        title: Text('Word Match (${_index + 1}/${_questions.length})'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: <Widget>[
              CalmCard(
                color: AppColors.moduleAlphabets,
                borderColor:
                    AppColors.moduleAlphabetsInk.withValues(alpha: 0.2),
                child: Column(
                  children: <Widget>[
                    const Text('Which letter starts this word?'),
                    const SizedBox(height: 8),
                    Text(
                      target.wordPrimary,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.moduleAlphabetsInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                  ),
                  itemCount: options.length,
                  itemBuilder: (context, i) {
                    final opt = options[i];
                    return CalmCard(
                      color: context.appSurface,
                      onTap: () => _answer(opt.key),
                      child: Center(
                        child: Text(
                          opt.symbol,
                          style: TextStyle(
                            fontSize: 54,
                            fontWeight: FontWeight.w800,
                            color: context.appPrimaryInk,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
