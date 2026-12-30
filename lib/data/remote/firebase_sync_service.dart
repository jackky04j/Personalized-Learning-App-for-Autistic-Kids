// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../core/config/app_metadata.dart';
import '../models/account_model.dart';
import '../models/child_profile.dart';
import '../models/learning_progress.dart';
import '../models/schedule_and_badge.dart';

/// Optional Cloud Firebase adapter (Authentication + Firestore).
/// Initializes only when native Firebase configuration (`google-services.json`)
/// is present; otherwise reports `isAvailable == false` so the app continues
/// running cleanly on local SQLite with zero crashes or fake network calls.
class FirebaseSyncService {
  FirebaseSyncService._();

  static final FirebaseSyncService instance = FirebaseSyncService._();

  bool _available = false;
  String _statusMessage = 'Offline Local Mode (SQLite)';

  bool get isAvailable => _available;
  String get statusMessage => _statusMessage;

  Future<void> tryInitialize() async {
    if (!AppMetadata.attemptFirebaseInit) {
      _available = false;
      _statusMessage = 'Offline Local Mode (SQLite)';
      return;
    }
    try {
      await Firebase.initializeApp();
      _available = true;
      _statusMessage = 'Cloud Sync Ready (Firebase)';
    } catch (_) {
      _available = false;
      _statusMessage = 'Offline Local Mode (SQLite)';
    }
  }

  Future<User?> signUpRemote({
    required String email,
    required String password,
  }) async {
    if (!_available) return null;
    final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return cred.user;
  }

  Future<User?> signInRemote({
    required String email,
    required String password,
  }) async {
    if (!_available) return null;
    final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return cred.user;
  }

  Future<void> signOutRemote() async {
    if (!_available) return;
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Ignore remote sign-out issues when offline.
    }
  }

  Future<void> pushAccount(AccountModel account) async {
    if (!_available || account.isGuest) return;
    if (FirebaseAuth.instance.currentUser?.uid != account.uid) return;
    try {
      await FirebaseFirestore.instance
          .collection('accounts')
          .doc(account.uid)
          .set(account.toFirestoreMap(), SetOptions(merge: true));
    } catch (_) {
      // Keep local write intact when offline.
    }
  }

  Future<void> pushChild(ChildProfile profile) async {
    if (!_available) return;
    if (FirebaseAuth.instance.currentUser?.uid != profile.ownerUid) return;
    try {
      await FirebaseFirestore.instance
          .collection('accounts')
          .doc(profile.ownerUid)
          .collection('children')
          .doc(profile.id)
          .set(profile.toFirestoreMap(), SetOptions(merge: true));
    } catch (_) {
      // Silent retry next sync.
    }
  }

  Future<void> pushProgress(String ownerUid, LearningProgress progress) async {
    if (!_available) return;
    if (FirebaseAuth.instance.currentUser?.uid != ownerUid) return;
    try {
      await FirebaseFirestore.instance
          .collection('accounts')
          .doc(ownerUid)
          .collection('children')
          .doc(progress.childId)
          .collection('progress')
          .doc(progress.itemKey)
          .set(progress.toFirestoreMap(), SetOptions(merge: true));
    } catch (_) {
      // Ignore offline.
    }
  }

  Future<void> pushAttempt(String ownerUid, LearningAttempt attempt) async {
    if (!_available) return;
    if (FirebaseAuth.instance.currentUser?.uid != ownerUid) return;
    try {
      await FirebaseFirestore.instance
          .collection('accounts')
          .doc(ownerUid)
          .collection('children')
          .doc(attempt.childId)
          .collection('attempts')
          .doc(attempt.id)
          .set(attempt.toFirestoreMap());
    } catch (_) {
      // Ignore offline.
    }
  }

  Future<void> pushBadge(String ownerUid, UnlockedBadge badge) async {
    if (!_available) return;
    if (FirebaseAuth.instance.currentUser?.uid != ownerUid) return;
    try {
      await FirebaseFirestore.instance
          .collection('accounts')
          .doc(ownerUid)
          .collection('children')
          .doc(badge.childId)
          .collection('badges')
          .doc(badge.badgeId)
          .set(badge.toFirestoreMap());
    } catch (_) {
      // Ignore offline.
    }
  }

  Future<void> pushSchedule(String ownerUid, LearningSchedule schedule) async {
    if (!_available) return;
    if (FirebaseAuth.instance.currentUser?.uid != ownerUid) return;
    try {
      await FirebaseFirestore.instance
          .collection('accounts')
          .doc(ownerUid)
          .collection('children')
          .doc(schedule.childId)
          .collection('schedules')
          .doc(schedule.id)
          .set(schedule.toFirestoreMap(), SetOptions(merge: true));
    } catch (_) {
      // Ignore offline.
    }
  }

  Future<void> pushSession(String ownerUid, DailySessionSummary session) async {
    if (!_available) return;
    if (FirebaseAuth.instance.currentUser?.uid != ownerUid) return;
    try {
      await FirebaseFirestore.instance
          .collection('accounts')
          .doc(ownerUid)
          .collection('children')
          .doc(session.childId)
          .collection('sessions')
          .doc(session.dateKey)
          .set(session.toFirestoreMap(), SetOptions(merge: true));
    } catch (_) {
      // Ignore offline.
    }
  }
}
