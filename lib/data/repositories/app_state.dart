// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/date_utils_x.dart';
import '../../core/utils/security_utils.dart';
import '../../core/utils/star_rating.dart';
import '../../domain/adaptive/adaptive_engine.dart';
import '../../domain/audio/speech_recognition_service.dart';
import '../../domain/audio/tts_service.dart';
import '../../domain/gamification/gamification_engine.dart';
import '../local/local_auth_dao.dart';
import '../local/local_learning_dao.dart';
import '../models/account_model.dart';
import '../models/child_profile.dart';
import '../models/learning_progress.dart';
import '../models/lesson_item.dart';
import '../models/schedule_and_badge.dart';
import '../models/sensory_profile.dart';
import '../remote/firebase_sync_service.dart';

/// Lightweight centralized state coordinator (`ChangeNotifier`) bridging
/// UI screens, offline SQLite persistence, Firebase sync, TTS, and domain engines.
class AppState extends ChangeNotifier {
  AppState({
    LocalAuthDao? authDao,
    LocalLearningDao? learningDao,
    TtsService? ttsService,
    SpeechRecognitionService? speechRecognitionService,
  })  : _authDao = authDao ?? const LocalAuthDao(),
        _learningDao = learningDao ?? const LocalLearningDao(),
        tts = ttsService ?? TtsService(),
        speechRecognition =
            speechRecognitionService ?? SpeechRecognitionService();

  static const String _prefActiveUid = 'pippo_active_uid';
  static const String _prefDarkMode = 'pippo_dark_mode';

  final LocalAuthDao _authDao;
  final LocalLearningDao _learningDao;
  final TtsService tts;
  final SpeechRecognitionService speechRecognition;

  AccountModel? _account;
  List<ChildProfile> _children = const <ChildProfile>[];
  ChildProfile? _activeChild;
  Map<String, LearningProgress> _progressMap =
      const <String, LearningProgress>{};
  List<LearningAttempt> _recentAttempts = const <LearningAttempt>[];
  List<UnlockedBadge> _badges = const <UnlockedBadge>[];
  List<LearningSchedule> _schedules = const <LearningSchedule>[];
  List<DailySessionSummary> _recentSessions = const <DailySessionSummary>[];
  DailySessionSummary? _todaySession;

  bool _initialized = false;
  bool _busy = false;
  bool _isDarkMode = false;
  DateTime? _sessionStartedAt;
  bool _breakReminderShown = false;

  // ---------------- GETTERS ----------------

  bool get initialized => _initialized;
  bool get busy => _busy;
  bool get isDarkMode => _isDarkMode;
  bool get isSignedIn => _account != null;
  AccountModel? get account => _account;
  List<ChildProfile> get children => _children;
  ChildProfile? get activeChild => _activeChild;
  SensoryProfile get sensory =>
      _activeChild?.sensoryProfile ?? const SensoryProfile();
  Map<String, LearningProgress> get progressMap => _progressMap;
  List<LearningAttempt> get recentAttempts => _recentAttempts;
  List<UnlockedBadge> get badges => _badges;
  Set<String> get unlockedBadgeIds => _badges.map((b) => b.badgeId).toSet();
  List<LearningSchedule> get schedules => _schedules;
  List<DailySessionSummary> get recentSessions => _recentSessions;
  DailySessionSummary? get todaySession => _todaySession;
  String get syncStatus => FirebaseSyncService.instance.statusMessage;
  bool get isCloudConnected => FirebaseSyncService.instance.isAvailable;

  int get totalTodaySeconds {
    final saved = _todaySession?.durationSeconds ?? 0;
    final live = _sessionStartedAt == null
        ? 0
        : DateTime.now().difference(_sessionStartedAt!).inSeconds;
    return saved + live;
  }

  bool get shouldSuggestBreak {
    if (_breakReminderShown || _activeChild == null) return false;
    final limitSecs = _activeChild!.sensoryProfile.sessionLimitMinutes * 60;
    return totalTodaySeconds >= limitSecs;
  }

  void markBreakReminderShown() {
    _breakReminderShown = true;
    notifyListeners();
  }

  LessonItem? get recommendedLesson {
    final child = _activeChild;
    if (child == null) return null;
    return AdaptiveEngine.recommendNextLesson(child, _progressMap);
  }

  LearningProgress? progressFor(String itemKey) => _progressMap[itemKey];

  int starsForModule(String module) {
    return _progressMap.values
        .where((p) => p.module == module)
        .fold<int>(0, (sum, p) => sum + p.bestStars);
  }

  int completedCountForModule(String module) {
    return _progressMap.values
        .where((p) => p.module == module && p.bestStars > 0)
        .length;
  }

  // ---------------- BOOTSTRAP ----------------

  Future<void> initialize() async {
    if (_initialized) return;
    await FirebaseSyncService.instance.tryInitialize();
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_prefDarkMode) ?? false;
    final savedUid = prefs.getString(_prefActiveUid);
    if (savedUid != null && savedUid.isNotEmpty) {
      final acc = await _authDao.getByUid(savedUid);
      if (acc != null) {
        _account = acc;
        await _loadAccountData();
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> setDarkMode(bool enabled) async {
    if (_isDarkMode == enabled) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefDarkMode, enabled);
    _isDarkMode = enabled;
    notifyListeners();
  }

  Future<void> _persistActiveUid(String? uid) async {
    final prefs = await SharedPreferences.getInstance();
    if (uid == null) {
      await prefs.remove(_prefActiveUid);
    } else {
      await prefs.setString(_prefActiveUid, uid);
    }
  }

  Future<void> _loadAccountData() async {
    final acc = _account;
    if (acc == null) return;
    _children = await _learningDao.listChildren(acc.uid);
    if (_children.isNotEmpty) {
      _activeChild = _children.firstWhere(
        (c) => c.id == acc.activeChildId,
        orElse: () => _children.first,
      );
      await _loadChildData(_activeChild!);
    } else {
      _activeChild = null;
      _progressMap = const <String, LearningProgress>{};
      _recentAttempts = const <LearningAttempt>[];
      _badges = const <UnlockedBadge>[];
      _schedules = const <LearningSchedule>[];
      _recentSessions = const <DailySessionSummary>[];
      _todaySession = null;
    }
  }

  Future<void> _loadChildData(ChildProfile child) async {
    _progressMap = await _learningDao.loadProgressMap(child.id);
    _recentAttempts = await _learningDao.recentAttempts(child.id, limit: 30);
    _badges = await _learningDao.listBadges(child.id);
    _schedules = await _learningDao.listSchedules(child.id);
    _recentSessions = await _learningDao.recentSessions(child.id, limit: 7);
    final today = DateUtilsX.todayKey();
    _todaySession = await _learningDao.getSession(child.id, today);
    _sessionStartedAt = DateTime.now();
    _breakReminderShown = false;
    await tts.applyProfile(child.sensoryProfile);
  }

  // ---------------- AUTH ----------------

  Future<void> signUp({
    required String displayName,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _busy = true;
    notifyListeners();
    try {
      String? remoteUid;
      if (FirebaseSyncService.instance.isAvailable) {
        final user = await FirebaseSyncService.instance.signUpRemote(
          email: email,
          password: password,
        );
        remoteUid = user?.uid;
      }
      final acc = await _authDao.register(
        displayName: displayName,
        email: email,
        password: password,
        role: role,
        forcedUid: remoteUid,
      );
      _account = acc;
      await _persistActiveUid(acc.uid);
      unawaited(FirebaseSyncService.instance.pushAccount(acc));
      await _loadAccountData();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _busy = true;
    notifyListeners();
    try {
      AccountModel? acc;
      if (FirebaseSyncService.instance.isAvailable) {
        final user = await FirebaseSyncService.instance.signInRemote(
          email: email,
          password: password,
        );
        if (user != null) {
          acc = await _authDao.getByUid(user.uid);
          if (acc == null) {
            final now = DateTime.now();
            acc = await _authDao.upsertRemoteAccount(
              AccountModel(
                uid: user.uid,
                displayName: user.displayName ?? email.split('@').first,
                email: email.trim().toLowerCase(),
                role: UserRole.parent,
                createdAt: now,
                updatedAt: now,
              ),
            );
          }
        }
      }
      acc ??= await _authDao.login(email: email, password: password);
      _account = acc;
      await _persistActiveUid(acc.uid);
      await _loadAccountData();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> enterDemoMode() async {
    _busy = true;
    notifyListeners();
    try {
      final guest = await _authDao.getOrCreateGuest();
      _account = guest;
      await _persistActiveUid(guest.uid);
      await _loadAccountData();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await flushSessionTime();
    await tts.stop();
    await FirebaseSyncService.instance.signOutRemote();
    await _persistActiveUid(null);
    _account = null;
    _children = const <ChildProfile>[];
    _activeChild = null;
    _progressMap = const <String, LearningProgress>{};
    _recentAttempts = const <LearningAttempt>[];
    _badges = const <UnlockedBadge>[];
    _schedules = const <LearningSchedule>[];
    _recentSessions = const <DailySessionSummary>[];
    _todaySession = null;
    notifyListeners();
  }

  // ---------------- CHILD PROFILES ----------------

  Future<ChildProfile> createChildProfile({
    required String name,
    required int ageYears,
    required String avatarColorHex,
    SensoryProfile sensoryProfile = const SensoryProfile(),
  }) async {
    final acc = _account;
    if (acc == null) throw StateError('Not signed in');
    final now = DateTime.now();
    final profile = ChildProfile(
      id: SecurityUtils.generateId('child'),
      ownerUid: acc.uid,
      name: name.trim(),
      ageYears: ageYears.clamp(1, 18),
      avatarColorHex: avatarColorHex,
      sensoryProfile: sensoryProfile,
      createdAt: now,
      updatedAt: now,
    );
    await _learningDao.upsertChild(profile);
    unawaited(FirebaseSyncService.instance.pushChild(profile));

    final updatedAcc = acc.copyWith(activeChildId: profile.id, updatedAt: now);
    await _authDao.updateAccount(updatedAcc);
    _account = updatedAcc;
    unawaited(FirebaseSyncService.instance.pushAccount(updatedAcc));

    await _loadAccountData();
    notifyListeners();
    return profile;
  }

  Future<void> selectActiveChild(String childId) async {
    final acc = _account;
    if (acc == null) return;
    await flushSessionTime();
    final found = _children.where((c) => c.id == childId).toList();
    if (found.isEmpty) return;
    final updatedAcc = acc.copyWith(
      activeChildId: childId,
      updatedAt: DateTime.now(),
    );
    await _authDao.updateAccount(updatedAcc);
    _account = updatedAcc;
    _activeChild = found.first;
    await _loadChildData(_activeChild!);
    unawaited(FirebaseSyncService.instance.pushAccount(updatedAcc));
    notifyListeners();
  }

  Future<void> updateSensoryProfile(SensoryProfile sensoryProfile) async {
    final child = _activeChild;
    if (child == null) return;
    final updated = child.copyWith(
      sensoryProfile: sensoryProfile,
      updatedAt: DateTime.now(),
    );
    await _saveChildUpdate(updated);
    await tts.applyProfile(sensoryProfile);
    notifyListeners();
  }

  Future<void> toggleAssignedTask(String itemKey) async {
    final child = _activeChild;
    if (child == null) return;
    final next = List<String>.from(child.assignedTaskKeys);
    if (next.contains(itemKey)) {
      next.remove(itemKey);
    } else if (next.length < 20) {
      next.add(itemKey);
    }
    final updated = child.copyWith(
      assignedTaskKeys: next,
      updatedAt: DateTime.now(),
    );
    await _saveChildUpdate(updated);
    notifyListeners();
  }

  Future<void> deleteChildProfile(String childId) async {
    final acc = _account;
    if (acc == null || _children.length <= 1) return;
    await _learningDao.deleteChild(childId);
    final remaining = _children.where((c) => c.id != childId).toList();
    final nextId = remaining.isNotEmpty ? remaining.first.id : null;
    final updatedAcc = acc.copyWith(
      activeChildId: nextId,
      clearActiveChild: nextId == null,
      updatedAt: DateTime.now(),
    );
    await _authDao.updateAccount(updatedAcc);
    _account = updatedAcc;
    await _loadAccountData();
    notifyListeners();
  }

  Future<void> _saveChildUpdate(ChildProfile updated) async {
    await _learningDao.upsertChild(updated);
    _activeChild = updated;
    _children = _children
        .map((c) => c.id == updated.id ? updated : c)
        .toList(growable: false);
    unawaited(FirebaseSyncService.instance.pushChild(updated));
  }

  // ---------------- RECORDING PROGRESS & REWARDS ----------------

  /// Records a completed attempt, updates aggregate progress, recalculates
  /// daily streak, increments session rollups, and unlocks new milestone badges.
  /// Returns the list of newly unlocked badge IDs.
  Future<List<String>> recordAttempt({
    required String itemKey,
    required String module,
    required String stage,
    required int stars,
    required double avgDeviationPx,
    required double coverageRatio,
    int durationMs = 0,
    int stageBit = 0,
  }) async {
    final child = _activeChild;
    final acc = _account;
    if (child == null || acc == null) return const <String>[];

    final now = DateTime.now();
    final clampedStars = stars.clamp(1, StarRating.maxStars);
    final attempt = LearningAttempt(
      id: SecurityUtils.generateId('att'),
      childId: child.id,
      itemKey: itemKey,
      module: module,
      stage: stage,
      stars: clampedStars,
      avgDeviationPx: avgDeviationPx,
      coverageRatio: coverageRatio.clamp(0.0, 1.0),
      durationMs: durationMs.clamp(0, 3600000),
      timestamp: now,
    );
    await _learningDao.insertAttempt(attempt);
    unawaited(FirebaseSyncService.instance.pushAttempt(acc.uid, attempt));

    // Update aggregate item progress (for curriculum items).
    final prev = _progressMap[itemKey];
    int starDelta = 0;
    if (module != 'calm') {
      final newBestStars = prev == null
          ? clampedStars
          : (clampedStars > prev.bestStars ? clampedStars : prev.bestStars);
      starDelta = newBestStars - (prev?.bestStars ?? 0);
      final newBestAcc = prev == null
          ? avgDeviationPx
          : (avgDeviationPx < prev.bestAccuracyPx
              ? avgDeviationPx
              : prev.bestAccuracyPx);
      final updatedProg = LearningProgress(
        childId: child.id,
        itemKey: itemKey,
        module: module,
        bestStars: newBestStars,
        attemptsCount: (prev?.attemptsCount ?? 0) + 1,
        bestAccuracyPx: newBestAcc,
        lastAccuracyPx: avgDeviationPx,
        completedStages: (prev?.completedStages ?? 0) | stageBit,
        needsSupport: clampedStars < StarRating.extraGuidanceThreshold &&
            newBestStars < StarRating.extraGuidanceThreshold,
        updatedAt: now,
      );
      await _learningDao.upsertProgress(updatedProg);
      _progressMap = Map<String, LearningProgress>.from(_progressMap)
        ..[itemKey] = updatedProg;
      unawaited(
          FirebaseSyncService.instance.pushProgress(acc.uid, updatedProg));
    }

    // Update daily session summary.
    final today = DateUtilsX.todayKey();
    final liveSecs = _sessionStartedAt == null
        ? 0
        : now.difference(_sessionStartedAt!).inSeconds;
    _sessionStartedAt = now;
    final currentSess = _todaySession;
    final nextSess = DailySessionSummary(
      childId: child.id,
      dateKey: today,
      durationSeconds: (currentSess?.durationSeconds ?? 0) + liveSecs,
      lessonsCompleted:
          (currentSess?.lessonsCompleted ?? 0) + (module == 'calm' ? 0 : 1),
      calmBreaksTaken:
          (currentSess?.calmBreaksTaken ?? 0) + (module == 'calm' ? 1 : 0),
      updatedAt: now,
    );
    await _learningDao.upsertSession(nextSess);
    _todaySession = nextSess;
    unawaited(FirebaseSyncService.instance.pushSession(acc.uid, nextSess));

    // Update child streak & totals.
    final nextStreak = GamificationEngine.computeNextStreak(
      currentStreak: child.streakCount,
      lastActiveDate: child.lastActiveDate,
      todayKey: today,
    );
    final updatedChild = child.copyWith(
      streakCount: nextStreak,
      lastActiveDate: today,
      totalStars: child.totalStars + starDelta,
      totalSessions: child.totalSessions + (currentSess == null ? 1 : 0),
      updatedAt: now,
    );
    await _saveChildUpdate(updatedChild);

    // Evaluate milestone badges.
    final totalAttempts = await _learningDao.countAttempts(child.id);
    final newBadgeIds = GamificationEngine.evaluateNewBadges(
      alreadyUnlocked: unlockedBadgeIds,
      progressMap: _progressMap,
      totalStars: updatedChild.totalStars,
      streakCount: updatedChild.streakCount,
      totalAttempts: totalAttempts,
      calmBreakUsed: module == 'calm' || (nextSess.calmBreaksTaken > 0),
    );
    for (final badgeId in newBadgeIds) {
      final badge = UnlockedBadge(
        childId: child.id,
        badgeId: badgeId,
        unlockedAt: now,
      );
      await _learningDao.insertBadge(badge);
      unawaited(FirebaseSyncService.instance.pushBadge(acc.uid, badge));
    }

    _badges = await _learningDao.listBadges(child.id);
    _recentAttempts = await _learningDao.recentAttempts(child.id, limit: 30);
    _recentSessions = await _learningDao.recentSessions(child.id, limit: 7);
    notifyListeners();
    return newBadgeIds;
  }

  Future<void> flushSessionTime() async {
    final child = _activeChild;
    final acc = _account;
    final started = _sessionStartedAt;
    if (child == null || acc == null || started == null) return;
    final now = DateTime.now();
    final delta = now.difference(started).inSeconds;
    _sessionStartedAt = now;
    if (delta <= 0) return;

    final today = DateUtilsX.todayKey();
    final curr = _todaySession;
    final next = DailySessionSummary(
      childId: child.id,
      dateKey: today,
      durationSeconds: (curr?.durationSeconds ?? 0) + delta,
      lessonsCompleted: curr?.lessonsCompleted ?? 0,
      calmBreaksTaken: curr?.calmBreaksTaken ?? 0,
      updatedAt: now,
    );
    await _learningDao.upsertSession(next);
    _todaySession = next;
    unawaited(FirebaseSyncService.instance.pushSession(acc.uid, next));
  }

  // ---------------- SCHEDULES & EXPORT ----------------

  Future<void> saveSchedule({
    required String title,
    required String module,
    required int hour,
    required int minute,
    List<int> daysOfWeek = const <int>[1, 2, 3, 4, 5],
  }) async {
    final child = _activeChild;
    final acc = _account;
    if (child == null || acc == null) return;
    final sched = LearningSchedule(
      id: SecurityUtils.generateId('sch'),
      childId: child.id,
      title: title.trim(),
      module: module,
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
      daysOfWeek: daysOfWeek,
      enabled: true,
      updatedAt: DateTime.now(),
    );
    await _learningDao.upsertSchedule(sched);
    unawaited(FirebaseSyncService.instance.pushSchedule(acc.uid, sched));
    _schedules = await _learningDao.listSchedules(child.id);
    notifyListeners();
  }

  Future<void> toggleSchedule(LearningSchedule schedule, bool enabled) async {
    final acc = _account;
    if (acc == null) return;
    final updated = schedule.copyWith(
      enabled: enabled,
      updatedAt: DateTime.now(),
    );
    await _learningDao.upsertSchedule(updated);
    unawaited(FirebaseSyncService.instance.pushSchedule(acc.uid, updated));
    _schedules = await _learningDao.listSchedules(schedule.childId);
    notifyListeners();
  }

  Future<void> removeSchedule(String scheduleId) async {
    final child = _activeChild;
    if (child == null) return;
    await _learningDao.deleteSchedule(scheduleId);
    _schedules = await _learningDao.listSchedules(child.id);
    notifyListeners();
  }

  Future<Map<String, dynamic>> exportActiveChildReport() async {
    final child = _activeChild;
    if (child == null) return <String, dynamic>{};
    return _learningDao.exportChildReport(child);
  }

  @override
  void dispose() {
    tts.dispose();
    speechRecognition.dispose();
    super.dispose();
  }
}
