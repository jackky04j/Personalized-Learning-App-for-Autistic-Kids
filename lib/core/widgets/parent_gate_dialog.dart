// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ParentGateQuestion {
  const ParentGateQuestion({required this.left, required this.right});

  final int left;
  final int right;

  int get answer => left * right;

  static bool isValidFactorPair(int left, int right) =>
      left >= 3 && right >= 3 && left * right <= 50;

  static ParentGateQuestion random({Random? random}) {
    final rng = random ?? Random();
    final validPairs = <(int, int)>[
      for (var left = 3; left <= 10; left++)
        for (var right = 3; right <= 10; right++)
          if (isValidFactorPair(left, right)) (left, right),
    ];
    final (left, right) = validPairs[rng.nextInt(validPairs.length)];
    return ParentGateQuestion(left: left, right: right);
  }
}

/// Child-safe Parent Gate dialog protecting Guardian Dashboard & settings
/// so young learners cannot accidentally alter sensory or account settings.
Future<bool> showParentGateDialog(BuildContext context) async {
  final question = ParentGateQuestion.random();
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _ParentGateDialog(question: question),
  );
  return result ?? false;
}

class _ParentGateDialog extends StatefulWidget {
  const _ParentGateDialog({required this.question});

  final ParentGateQuestion question;

  @override
  State<_ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<_ParentGateDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == widget.question.answer) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = 'Not quite right, try again');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.appSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      title: const Row(
        children: <Widget>[
          Icon(Icons.shield_rounded, color: AppColors.primary),
          SizedBox(width: 10),
          Text('For Grown-Ups'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Please solve this quick check to open the Guardian Dashboard:',
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: context.appPrimarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${widget.question.left} × ${widget.question.right} = ?',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: context.appPrimaryInk,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Answer',
              errorText: _error,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(110, 46),
          ),
          onPressed: _submit,
          child: const Text('Enter'),
        ),
      ],
    );
  }
}
