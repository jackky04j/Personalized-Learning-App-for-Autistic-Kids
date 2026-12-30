// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

/// Tracing evaluation tolerance mode.
enum DifficultyMode {
  easy('easy', 'Easy & Forgiving', 'Wider tracing guide for beginners'),
  adaptive('adaptive', 'Adaptive (Recommended)',
      'Gently adjusts to your child’s pace'),
  standard('standard', 'Standard', 'Balanced precision for steady practice'),
  paperExact('paperExact', 'Paper Exact (4px / 20px)',
      'Uses exact thresholds from Report Sec. 3.4');

  const DifficultyMode(this.key, this.label, this.description);
  final String key;
  final String label;
  final String description;

  static DifficultyMode fromKey(String? raw) {
    return DifficultyMode.values.firstWhere(
      (d) => d.key == raw,
      orElse: () => DifficultyMode.adaptive,
    );
  }
}

/// Sensory and audio profile captured during Pippo onboarding and editable
/// anytime inside the Guardian Dashboard (Report Sec. 3.3.1 & 3.7.3).
class SensoryProfile {
  const SensoryProfile({
    this.audioEnabled = true,
    this.voiceGender = 'female',
    this.speechRate = 0.45,
    this.speechPitch = 1.0,
    this.volume = 0.85,
    this.reducedMotion = false,
    this.highContrast = false,
    this.difficultyMode = DifficultyMode.adaptive,
    this.dailyGoalLessons = 5,
    this.sessionLimitMinutes = 20,
  });

  final bool audioEnabled;
  final String voiceGender; // 'female' | 'male'
  final double speechRate; // 0.2 .. 1.0
  final double speechPitch; // 0.5 .. 2.0
  final double volume; // 0.0 .. 1.0
  final bool reducedMotion;
  final bool highContrast;
  final DifficultyMode difficultyMode;
  final int dailyGoalLessons;
  final int sessionLimitMinutes;

  SensoryProfile copyWith({
    bool? audioEnabled,
    String? voiceGender,
    double? speechRate,
    double? speechPitch,
    double? volume,
    bool? reducedMotion,
    bool? highContrast,
    DifficultyMode? difficultyMode,
    int? dailyGoalLessons,
    int? sessionLimitMinutes,
  }) {
    return SensoryProfile(
      audioEnabled: audioEnabled ?? this.audioEnabled,
      voiceGender: voiceGender ?? this.voiceGender,
      speechRate: (speechRate ?? this.speechRate).clamp(0.2, 1.0),
      speechPitch: (speechPitch ?? this.speechPitch).clamp(0.5, 2.0),
      volume: (volume ?? this.volume).clamp(0.0, 1.0),
      reducedMotion: reducedMotion ?? this.reducedMotion,
      highContrast: highContrast ?? this.highContrast,
      difficultyMode: difficultyMode ?? this.difficultyMode,
      dailyGoalLessons:
          (dailyGoalLessons ?? this.dailyGoalLessons).clamp(1, 20),
      sessionLimitMinutes:
          (sessionLimitMinutes ?? this.sessionLimitMinutes).clamp(5, 120),
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'audioEnabled': audioEnabled,
        'voiceGender': voiceGender,
        'speechRate': speechRate,
        'speechPitch': speechPitch,
        'volume': volume,
        'reducedMotion': reducedMotion,
        'highContrast': highContrast,
        'difficultyMode': difficultyMode.key,
        'dailyGoalLessons': dailyGoalLessons,
        'sessionLimitMinutes': sessionLimitMinutes,
      };

  factory SensoryProfile.fromMap(Map<String, dynamic> map) {
    return SensoryProfile(
      audioEnabled: map['audioEnabled'] as bool? ?? true,
      voiceGender: (map['voiceGender'] as String?) == 'male' ? 'male' : 'female',
      speechRate: ((map['speechRate'] as num?)?.toDouble() ?? 0.45).clamp(0.2, 1.0),
      speechPitch: ((map['speechPitch'] as num?)?.toDouble() ?? 1.0).clamp(0.5, 2.0),
      volume: ((map['volume'] as num?)?.toDouble() ?? 0.85).clamp(0.0, 1.0),
      reducedMotion: map['reducedMotion'] as bool? ?? false,
      highContrast: map['highContrast'] as bool? ?? false,
      difficultyMode: DifficultyMode.fromKey(map['difficultyMode'] as String?),
      dailyGoalLessons: ((map['dailyGoalLessons'] as num?)?.toInt() ?? 5).clamp(1, 20),
      sessionLimitMinutes:
          ((map['sessionLimitMinutes'] as num?)?.toInt() ?? 20).clamp(5, 120),
    );
  }
}
