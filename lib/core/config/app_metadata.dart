// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

/// Centralized application metadata and feature flags.
class AppMetadata {
  AppMetadata._();

  static const String appName = 'Pippo Learn';
  static const String appSubtitle = 'Personalized Learning for Autistic Kids';
  static const String version = '1.0.0';
  static const String institution =
      "Vidyavardhini's College of Engineering & Technology (VCET), Vasai";
  static const String mentor = 'Asst. Prof. Soniya Khatu';

  /// Educational disclaimer mandated by Section 1.3 of the Project Report.
  static const String clinicalDisclaimer =
      'Pippo Learn is a supplementary early-education tool. It does not '
      'diagnose Autism Spectrum Disorder or replace clinical therapy.';

  /// Virtual square reference canvas size used by the coordinate-based
  /// tracing evaluator so accuracy thresholds remain device-independent.
  static const double referenceCanvasSize = 300.0;

  /// Toggle cloud sync attempts once Firebase config files are provided.
  /// When false or unconfigured, the app runs seamlessly on local SQLite.
  static const bool attemptFirebaseInit = true;
}
