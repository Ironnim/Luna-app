import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../services/backup_service.dart';
import '../services/cycle_engine.dart';
import '../services/notification_service.dart';
import '../services/security_service.dart';
import '../theme/luna_theme.dart';
import 'luna_database.dart';

class StorageErrorEvent {
  const StorageErrorEvent(this.id);
  final int id;
}

class AppState extends ChangeNotifier {
  AppState({
    LunaDatabase? database,
    NotificationService? notifications,
    SecurityService? security,
  })  : _db = database ?? LunaDatabase.instance,
        _notifications = notifications ?? NotificationService.instance,
        _security = security ?? SecurityService();

  final LunaDatabase _db;
  final NotificationService _notifications;
  final SecurityService _security;

  bool _loaded = false;
  bool _locked = false;
  UserProfile _profile = const UserProfile();
  List<PeriodDay> _periodDays = [];
  Map<String, PeriodDay> _periodMap = {};
  List<DailyLog> _dailyLogs = [];
  Map<String, DailyLog> _logMap = {};
  List<LhTest> _lhTests = [];
  List<CycleReflection> _reflections = [];
  Map<String, CycleReflection> _reflectionMap = {};
  LunaReminderStrings? _reminderStrings;
  DateTime _selectedDate = todayDate();
  late CyclePrediction _prediction;
  late PregnancyStatus _pregnancy;
  int _errorSeq = 0;
  StorageErrorEvent? _lastStorageError;

  bool get loaded => _loaded;
  bool get locked => _locked;
  UserProfile get profile => _profile;
  LunaPalette get palette => LunaPalette.fromId(_profile.themeId);
  bool get isNightMode => _profile.themeId == LunaThemeId.midnightPlum;
  List<PeriodDay> get periodDays => _periodDays;
  List<DailyLog> get dailyLogs => _dailyLogs;
  List<LhTest> get lhTests => _lhTests;
  List<CycleReflection> get reflections => _reflections;
  DateTime get selectedDate => _selectedDate;
  CyclePrediction get prediction => _prediction;
  PregnancyStatus get pregnancy => _pregnancy;
  SecurityService get security => _security;
  StorageErrorEvent? get lastStorageError => _lastStorageError;

  void _emitStorageError() {
    _lastStorageError = StorageErrorEvent(++_errorSeq);
  }

  Future<void> initialize() async {
    await _notifications.init();
    _profile = await _db.loadProfile();
    _periodDays = await _db.loadPeriodDays();
    _dailyLogs = await _db.loadDailyLogs();
    _lhTests = await _db.loadLhTests();
    _reflections = await _db.loadCycleReflections();
    _rebuildIndexesAndPredictions();
    _locked = _profile.hasPin || _profile.biometricEnabled;
    _loaded = true;
    notifyListeners();
  }

  void setReminderStrings(LunaReminderStrings strings) {
    _reminderStrings = strings;
  }

  void _rebuildIndexesAndPredictions() {
    _periodMap = {for (final p in _periodDays) toIsoDate(p.date): p};
    _logMap = {for (final l in _dailyLogs) toIsoDate(l.date): l};
    _reflectionMap = {for (final r in _reflections) toIsoDate(r.cycleStart): r};
    _prediction = CycleEngine.predict(
      profile: _profile,
      periodDays: _periodDays,
      dailyLogs: _dailyLogs,
      lhTests: _lhTests,
    );
    _pregnancy = CycleEngine.computePregnancy(profile: _profile);
  }

  void _rescheduleSafely() {
    unawaited(
      _notifications
          .rescheduleReminders(
            profile: _profile,
            prediction: _prediction,
            strings: _reminderStrings,
          )
          .catchError((_) {}),
    );
  }

  PeriodDay? periodFor(DateTime date) => _periodMap[toIsoDate(date)];

  DailyLog logFor(DateTime date) =>
      _logMap[toIsoDate(date)] ?? DailyLog(date: dateOnly(date));

  CycleReflection? reflectionFor(DateTime cycleStart) =>
      _reflectionMap[toIsoDate(cycleStart)];

  SmartPeriodStatus smartPeriodStatus([DateTime? date]) {
    return CycleEngine.periodActionState(
      selectedDate: date ?? _selectedDate,
      periodDays: _periodDays,
      usualPeriodDays: _prediction.predictedPeriodLength,
    );
  }

  List<LhTest> lhTestsFor(DateTime date) {
    final key = toIsoDate(date);
    return _lhTests.where((t) => toIsoDate(t.date) == key).toList();
  }

  void selectDate(DateTime date) {
    _selectedDate = dateOnly(date);
    notifyListeners();
  }

  void lockIfEnabled() {
    if (_profile.hasPin || _profile.biometricEnabled) {
      _locked = true;
      notifyListeners();
    }
  }

  void unlock() {
    _locked = false;
    notifyListeners();
  }

  List<PeriodDay> _sortedPeriods(Iterable<PeriodDay> items) {
    return items.toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  List<DailyLog> _sortedLogs(Iterable<DailyLog> items) {
    return items.toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<void> completeOnboarding({
    required String displayName,
    required AppMode mode,
    required DateTime lastPeriodDate,
    required int cycleLength,
    required int periodLength,
    DateTime? dueDate,
  }) async {
    final start = dateOnly(lastPeriodDate);
    _profile = _profile.copyWith(
      displayName: displayName.trim(),
      mode: mode,
      lmpDate: start,
      dueDate: dueDate != null ? dateOnly(dueDate) : null,
      defaultCycleLength: cycleLength.clamp(21, 45),
      defaultPeriodLength: periodLength.clamp(2, 10),
      onboardingDone: true,
    );
    await _db.saveProfile(_profile);

    // Seed the user's most recent logged period span if no period days exist yet.
    if (_periodDays.isEmpty && mode != AppMode.pregnancy) {
      final today = todayDate();
      final batch = <PeriodDay>[];
      for (var i = 0; i < periodLength.clamp(2, 10); i++) {
        final d = addDays(start, i);
        if (!d.isAfter(today)) {
          final flow = (i == 0 || i == 1)
              ? FlowLevel.medium
              : (i == periodLength - 1 ? FlowLevel.light : FlowLevel.heavy);
          batch.add(PeriodDay(date: d, flow: flow));
        }
      }
      await _db.upsertPeriodDays(batch);
      _periodDays = await _db.loadPeriodDays();
    }

    _rebuildIndexesAndPredictions();
    _rescheduleSafely();
    notifyListeners();
  }

  /// Optimistically updates profile in memory first, then persists to SQLite.
  /// Rolls back cleanly and emits [lastStorageError] if persistence fails.
  Future<bool> updateProfile(
    UserProfile next, {
    bool reschedule = false,
  }) async {
    final prevProfile = _profile;
    _profile = next;
    _rebuildIndexesAndPredictions();
    notifyListeners();

    try {
      await _db.saveProfile(next);
      if (reschedule) _rescheduleSafely();
      return true;
    } catch (_) {
      _profile = prevProfile;
      _rebuildIndexesAndPredictions();
      _emitStorageError();
      notifyListeners();
      return false;
    }
  }

  Future<bool> setMode(AppMode mode) async {
    HapticFeedback.selectionClick();
    return updateProfile(_profile.copyWith(mode: mode), reschedule: true);
  }

  Future<bool> setTheme(LunaThemeId themeId) async {
    HapticFeedback.selectionClick();
    final nextPrevLight = themeId == LunaThemeId.midnightPlum
        ? _profile.previousLightThemeId
        : themeId;
    return updateProfile(
      _profile.copyWith(
        themeId: themeId,
        previousLightThemeId: nextPrevLight,
      ),
    );
  }

  Future<bool> toggleNightMode() async {
    HapticFeedback.lightImpact();
    if (_profile.themeId == LunaThemeId.midnightPlum) {
      final restore = _profile.previousLightThemeId == LunaThemeId.midnightPlum
          ? LunaThemeId.pinkCoral
          : _profile.previousLightThemeId;
      return updateProfile(_profile.copyWith(themeId: restore));
    } else {
      return updateProfile(
        _profile.copyWith(
          previousLightThemeId: _profile.themeId,
          themeId: LunaThemeId.midnightPlum,
        ),
      );
    }
  }

  Future<bool> setLanguage(String code, {LunaReminderStrings? reminderStrings}) async {
    HapticFeedback.selectionClick();
    if (reminderStrings != null) {
      _reminderStrings = reminderStrings;
    }
    return updateProfile(
      _profile.copyWith(languageCode: code),
      reschedule: true,
    );
  }

  Future<bool> toggleTempUnit() async {
    HapticFeedback.selectionClick();
    final next = _profile.tempUnit == TempUnit.celsius
        ? TempUnit.fahrenheit
        : TempUnit.celsius;
    return updateProfile(_profile.copyWith(tempUnit: next));
  }

  /// State 1 action (optimistic): logs Day 1 at [date] and auto-marks
  /// `usualPeriodDays` consecutive days (preserving existing symptoms/BBT/notes).
  Future<bool> startNewPeriod(
    DateTime date, {
    FlowLevel flow = FlowLevel.medium,
  }) async {
    HapticFeedback.mediumImpact();
    final prevPeriods = List<PeriodDay>.of(_periodDays);
    final prevLogs = List<DailyLog>.of(_dailyLogs);

    final start = dateOnly(date);
    final usual = _prediction.predictedPeriodLength.clamp(2, 10);
    final nextPeriodMap = Map<String, PeriodDay>.of(_periodMap);
    final nextLogMap = Map<String, DailyLog>.of(_logMap);
    final daysToMark = <PeriodDay>[];
    final logsToWrite = <DailyLog>[];

    for (var i = 0; i < usual; i++) {
      final d = addDays(start, i);
      final iso = toIsoDate(d);
      final dayFlow = i == usual - 1 ? FlowLevel.light : flow;
      final pd = PeriodDay(date: d, flow: dayFlow);
      daysToMark.add(pd);
      nextPeriodMap[iso] = pd;

      final existing = nextLogMap[iso] ?? DailyLog(date: d);
      final updatedLog = existing.copyWith(flow: dayFlow);
      logsToWrite.add(updatedLog);
      nextLogMap[iso] = updatedLog;
    }

    _periodDays = _sortedPeriods(nextPeriodMap.values);
    _dailyLogs = _sortedLogs(nextLogMap.values);
    _rebuildIndexesAndPredictions();
    notifyListeners();

    try {
      await _db.upsertDailyLogs(logsToWrite);
      await _db.upsertPeriodDays(daysToMark);
      _rescheduleSafely();
      return true;
    } catch (_) {
      _periodDays = prevPeriods;
      _dailyLogs = prevLogs;
      _rebuildIndexesAndPredictions();
      _emitStorageError();
      notifyListeners();
      return false;
    }
  }

  /// State 2 action (optimistic): unmarks [date] and clears all remaining
  /// consecutive auto-filled future period days while preserving non-flow logs.
  Future<bool> endPeriodFrom(DateTime date) async {
    HapticFeedback.lightImpact();
    final prevPeriods = List<PeriodDay>.of(_periodDays);
    final prevLogs = List<DailyLog>.of(_dailyLogs);

    final start = dateOnly(date);
    final nextPeriodMap = Map<String, PeriodDay>.of(_periodMap);
    final nextLogMap = Map<String, DailyLog>.of(_logMap);
    final toRemove = <DateTime>[];
    final logsToWrite = <DailyLog>[];

    var cursor = start;
    while (nextPeriodMap.containsKey(toIsoDate(cursor))) {
      final iso = toIsoDate(cursor);
      toRemove.add(cursor);
      nextPeriodMap.remove(iso);
      final existing = nextLogMap[iso];
      if (existing != null && existing.flow != null) {
        final cleared = existing.copyWith(clearFlow: true);
        logsToWrite.add(cleared);
        if (cleared.hasAnyData) {
          nextLogMap[iso] = cleared;
        } else {
          nextLogMap.remove(iso);
        }
      }
      cursor = addDays(cursor, 1);
    }

    _periodDays = _sortedPeriods(nextPeriodMap.values);
    _dailyLogs = _sortedLogs(nextLogMap.values);
    _rebuildIndexesAndPredictions();
    notifyListeners();

    try {
      await _db.upsertDailyLogs(logsToWrite);
      await _db.deletePeriodDays(toRemove);
      _rescheduleSafely();
      return true;
    } catch (_) {
      _periodDays = prevPeriods;
      _dailyLogs = prevLogs;
      _rebuildIndexesAndPredictions();
      _emitStorageError();
      notifyListeners();
      return false;
    }
  }

  /// State 3 action (optimistic): adds strictly 1 extra day at [date].
  Future<bool> extendPeriodOneDay(
    DateTime date, {
    FlowLevel flow = FlowLevel.light,
  }) async {
    HapticFeedback.lightImpact();
    final prevPeriods = List<PeriodDay>.of(_periodDays);
    final prevLogs = List<DailyLog>.of(_dailyLogs);

    final d = dateOnly(date);
    final iso = toIsoDate(d);
    final pd = PeriodDay(date: d, flow: flow);
    final updatedLog = logFor(d).copyWith(flow: flow);

    final nextPeriodMap = Map<String, PeriodDay>.of(_periodMap)..[iso] = pd;
    final nextLogMap = Map<String, DailyLog>.of(_logMap)..[iso] = updatedLog;

    _periodDays = _sortedPeriods(nextPeriodMap.values);
    _dailyLogs = _sortedLogs(nextLogMap.values);
    _rebuildIndexesAndPredictions();
    notifyListeners();

    try {
      await _db.upsertPeriodDay(pd);
      await _db.upsertDailyLog(updatedLog);
      _rescheduleSafely();
      return true;
    } catch (_) {
      _periodDays = prevPeriods;
      _dailyLogs = prevLogs;
      _rebuildIndexesAndPredictions();
      _emitStorageError();
      notifyListeners();
      return false;
    }
  }

  Future<bool> togglePeriodDay(
    DateTime date, {
    FlowLevel flow = FlowLevel.medium,
  }) async {
    HapticFeedback.lightImpact();
    final prevPeriods = List<PeriodDay>.of(_periodDays);
    final prevLogs = List<DailyLog>.of(_dailyLogs);

    final d = dateOnly(date);
    final key = toIsoDate(d);
    final wasPeriod = _periodMap.containsKey(key);
    final nextPeriodMap = Map<String, PeriodDay>.of(_periodMap);
    final nextLogMap = Map<String, DailyLog>.of(_logMap);
    DailyLog? logWrite;

    if (wasPeriod) {
      nextPeriodMap.remove(key);
      final existingLog = nextLogMap[key];
      if (existingLog != null && existingLog.flow != null) {
        logWrite = existingLog.copyWith(clearFlow: true);
        if (logWrite.hasAnyData) {
          nextLogMap[key] = logWrite;
        } else {
          nextLogMap.remove(key);
        }
      }
    } else {
      nextPeriodMap[key] = PeriodDay(date: d, flow: flow);
      logWrite = (nextLogMap[key] ?? DailyLog(date: d)).copyWith(flow: flow);
      nextLogMap[key] = logWrite;
    }

    _periodDays = _sortedPeriods(nextPeriodMap.values);
    _dailyLogs = _sortedLogs(nextLogMap.values);
    _rebuildIndexesAndPredictions();
    notifyListeners();

    try {
      if (wasPeriod) {
        await _db.deletePeriodDay(d);
      } else {
        await _db.upsertPeriodDay(PeriodDay(date: d, flow: flow));
      }
      if (logWrite != null) {
        await _db.upsertDailyLog(logWrite);
      }
      _rescheduleSafely();
      return true;
    } catch (_) {
      _periodDays = prevPeriods;
      _dailyLogs = prevLogs;
      _rebuildIndexesAndPredictions();
      _emitStorageError();
      notifyListeners();
      return false;
    }
  }

  /// Optimistically saves daily log and keeps period_days synchronized.
  Future<bool> saveDailyLog(DailyLog log) async {
    HapticFeedback.lightImpact();
    final prevPeriods = List<PeriodDay>.of(_periodDays);
    final prevLogs = List<DailyLog>.of(_dailyLogs);

    final cleanDate = dateOnly(log.date);
    final key = toIsoDate(cleanDate);
    final normalized = DailyLog(
      date: cleanDate,
      flow: log.flow,
      cervicalMucus: log.cervicalMucus,
      symptoms: log.symptoms,
      moods: log.moods,
      intimacy: log.intimacy,
      bbtCelsius: log.bbtCelsius,
      notes: log.notes,
    );

    final nextLogMap = Map<String, DailyLog>.of(_logMap);
    if (normalized.hasAnyData) {
      nextLogMap[key] = normalized;
    } else {
      nextLogMap.remove(key);
    }

    final nextPeriodMap = Map<String, PeriodDay>.of(_periodMap);
    final shouldDeletePeriod = normalized.flow == null && nextPeriodMap.containsKey(key);
    if (normalized.flow != null) {
      nextPeriodMap[key] = PeriodDay(date: cleanDate, flow: normalized.flow!);
    } else if (shouldDeletePeriod) {
      nextPeriodMap.remove(key);
    }

    _dailyLogs = _sortedLogs(nextLogMap.values);
    _periodDays = _sortedPeriods(nextPeriodMap.values);
    _rebuildIndexesAndPredictions();
    notifyListeners();

    try {
      await _db.upsertDailyLog(normalized);
      if (normalized.flow != null) {
        await _db.upsertPeriodDay(PeriodDay(date: cleanDate, flow: normalized.flow!));
      } else if (shouldDeletePeriod) {
        await _db.deletePeriodDay(cleanDate);
      }
      _rescheduleSafely();
      return true;
    } catch (_) {
      _periodDays = prevPeriods;
      _dailyLogs = prevLogs;
      _rebuildIndexesAndPredictions();
      _emitStorageError();
      notifyListeners();
      return false;
    }
  }

  Future<void> addLhTest(LhTest test) async {
    HapticFeedback.mediumImpact();
    await _db.insertLhTest(test);
    _lhTests = await _db.loadLhTests();
    _rebuildIndexesAndPredictions();
    _rescheduleSafely();
    notifyListeners();
  }

  Future<void> updateLhTest(LhTest test) async {
    await _db.updateLhTest(test);
    _lhTests = await _db.loadLhTests();
    _rebuildIndexesAndPredictions();
    _rescheduleSafely();
    notifyListeners();
  }

  Future<bool> deleteLhTest(LhTest test) async {
    if (test.id == null) return false;
    final prevTests = List<LhTest>.of(_lhTests);
    _lhTests = _lhTests.where((t) => t.id != test.id).toList();
    _rebuildIndexesAndPredictions();
    notifyListeners();

    try {
      await _db.deleteLhTest(test.id!);
      if (test.imagePath != null) {
        try {
          final f = File(test.imagePath!);
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
      _rescheduleSafely();
      return true;
    } catch (_) {
      _lhTests = prevTests;
      _rebuildIndexesAndPredictions();
      _emitStorageError();
      notifyListeners();
      return false;
    }
  }

  Future<void> startProductTimer(
    int hours, {
    required String title,
    required String body,
  }) async {
    HapticFeedback.lightImpact();
    final end = DateTime.now().add(Duration(hours: hours));
    await _notifications.requestPermissions();
    await _notifications.scheduleProductTimer(
      triggerAt: end,
      title: title,
      body: body,
    );
    await updateProfile(
      _profile.copyWith(
        productTimerEndIso: end.toIso8601String(),
        productTimerHours: hours,
      ),
    );
  }

  Future<void> cancelProductTimer() async {
    HapticFeedback.selectionClick();
    await _notifications.cancelProductTimer();
    await updateProfile(_profile.copyWith(clearProductTimer: true));
  }

  Future<bool> saveCycleReflection(CycleReflection reflection) async {
    HapticFeedback.selectionClick();
    final prevReflections = List<CycleReflection>.of(_reflections);
    final key = toIsoDate(reflection.cycleStart);
    final nextMap = Map<String, CycleReflection>.of(_reflectionMap);
    if (reflection.tags.isEmpty && reflection.note.trim().isEmpty) {
      nextMap.remove(key);
    } else {
      nextMap[key] = reflection;
    }
    _reflections = nextMap.values.toList()
      ..sort((a, b) => b.cycleStart.compareTo(a.cycleStart));
    _rebuildIndexesAndPredictions();
    notifyListeners();

    try {
      await _db.upsertCycleReflection(reflection);
      return true;
    } catch (_) {
      _reflections = prevReflections;
      _rebuildIndexesAndPredictions();
      _emitStorageError();
      notifyListeners();
      return false;
    }
  }

  String exportBackupJson({DateTime? exportedAt}) {
    return BackupService.encodeBackup(
      profile: _profile,
      periodDays: _periodDays,
      dailyLogs: _dailyLogs,
      lhTests: _lhTests,
      reflections: _reflections,
      exportedAt: exportedAt,
    );
  }

  Future<bool> markBackupExported([DateTime? when]) {
    final ts = (when ?? DateTime.now()).toUtc().toIso8601String();
    return updateProfile(
      _profile.copyWith(
        lastBackupAtIso: ts,
        clearBackupReminderDismissedAt: true,
      ),
    );
  }

  Future<bool> dismissBackupReminder([DateTime? when]) {
    final ts = (when ?? DateTime.now()).toUtc().toIso8601String();
    return updateProfile(
      _profile.copyWith(backupReminderDismissedAtIso: ts),
    );
  }

  /// Performs an atomic SQLite transaction before mutating in-memory state so
  /// partial failures never corrupt existing user data.
  Future<bool> restoreBackup(LunaBackupData backup) async {
    final preservedProfile = backup.profile.copyWith(
      pinHash: _profile.pinHash,
      pinSalt: _profile.pinSalt,
      biometricEnabled: _profile.biometricEnabled,
      onboardingDone: true,
    );
    try {
      await _db.replaceAllData(
        profile: preservedProfile,
        periodDays: backup.periodDays,
        dailyLogs: backup.dailyLogs,
        lhTests: backup.lhTests,
        reflections: backup.reflections,
      );
      _profile = await _db.loadProfile();
      _periodDays = await _db.loadPeriodDays();
      _dailyLogs = await _db.loadDailyLogs();
      _lhTests = await _db.loadLhTests();
      _reflections = await _db.loadCycleReflections();
      _rebuildIndexesAndPredictions();
      _rescheduleSafely();
      notifyListeners();
      return true;
    } catch (_) {
      _emitStorageError();
      notifyListeners();
      return false;
    }
  }

  String timeAwareGreeting([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    final prefix = hour < 12
        ? 'Good morning'
        : (hour < 17 ? 'Good afternoon' : 'Good evening');
    final name = _profile.displayName.trim();
    return name.isEmpty ? prefix : '$prefix, $name';
  }
}
