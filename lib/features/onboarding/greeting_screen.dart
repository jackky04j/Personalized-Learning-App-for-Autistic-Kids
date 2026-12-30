// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/pippo_mascot.dart';
import '../../data/repositories/app_state.dart';

/// Friendly Pippo Greeting screen faithfully implementing Report Fig 3.5:
/// "Hi! I am Pippo, your new friend. What is your name?"
class GreetingScreen extends StatefulWidget {
  const GreetingScreen({super.key});

  @override
  State<GreetingScreen> createState() => _GreetingScreenState();
}

class _GreetingScreenState extends State<GreetingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int _ageYears = 5;
  Color _avatarColor = AppColors.avatarOptions.first;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().tts.speak(
            'Hi! I am Pippo, your new friend. What is your name?',
          );
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pushNamed(
      AppRoutes.sensorySetup,
      arguments: <String, dynamic>{
        'name': _nameController.text.trim(),
        'age': _ageYears,
        'color': AppColors.toHex(_avatarColor),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Speech bubble matching Fig 3.5
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3C4),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFFE6C86E),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        'Hi! I am Pippo, your new friend.\nWhat is your name?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: context.appTextPrimary,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Center(child: PippoMascot(size: 160, happy: true)),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      validator: (v) =>
                          Validators.displayName(v, field: 'child name'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        labelText: "Child's First Name",
                        prefixIcon: Icon(Icons.sentiment_satisfied_rounded),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Text(
                          "Child's Age",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: context.appPrimarySoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$_ageYears years',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: context.appPrimaryInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _ageYears.toDouble(),
                      min: 5,
                      max: 12,
                      divisions: 7,
                      label: '$_ageYears yrs',
                      onChanged: (v) => setState(() => _ageYears = v.round()),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pick a favorite badge color',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      children: AppColors.avatarOptions.map((c) {
                        final selected = c == _avatarColor;
                        return GestureDetector(
                          onTap: () => setState(() => _avatarColor = c),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(
                                      color: context.appTextPrimary,
                                      width: 3,
                                    )
                                  : null,
                            ),
                            child: selected
                                ? const Icon(Icons.check, color: Colors.white)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 26),
                    ElevatedButton.icon(
                      onPressed: _next,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Next: Sensory Comfort Setup'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
