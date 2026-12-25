import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../services/cycle_engine.dart';
import '../services/notification_service.dart';
import '../services/security_service.dart';
import '../theme/luna_theme.dart';
import 'luna_database.dart';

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

  Future<void> _syncAndReschedule() async {
    _periodDays = await _db.loadPeriodDays();
    _dailyLogs = await _db.loadDailyLogs();
    _rebuildIndexesAndPredictions();
    await _notifications.rescheduleReminders(
      profile: _profile,
      prediction: _prediction,
      strings: _reminderStrings,
    );
    notifyListeners();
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
    await _notifications.rescheduleReminders(
      profile: _profile,
      prediction: _prediction,
      strings: _reminderStrings,
    );
    notifyListeners();
  }

  Future<void> updateProfile(
    UserProfile next, {
    bool reschedule = false,
  }) async {
    _profile = next;
    await _db.saveProfile(_profile);
    _rebuildIndexesAndPredictions();
    if (reschedule) {
      await _notifications.rescheduleReminders(
        profile: _profile,
        prediction: _prediction,
        strings: _reminderStrings,
      );
    }
    notifyListeners();
  }

  Future<void> setMode(AppMode mode) async {
    HapticFeedback.selectionClick();
    await updateProfile(_profile.copyWith(mode: mode), reschedule: true);
  }

  Future<void> setTheme(LunaThemeId themeId) async {
    HapticFeedback.selectionClick();
    final nextPrevLight = themeId == LunaThemeId.midnightPlum
        ? _profile.previousLightThemeId
        : themeId;
    await updateProfile(
      _profile.copyWith(
        themeId: themeId,
        previousLightThemeId: nextPrevLight,
      ),
    );
  }

  Future<void> toggleNightMode() async {
    HapticFeedback.lightImpact();
    if (_profile.themeId == LunaThemeId.midnightPlum) {
      final restore = _profile.previousLightThemeId == LunaThemeId.midnightPlum
          ? LunaThemeId.pinkCoral
          : _profile.previousLightThemeId;
      await updateProfile(_profile.copyWith(themeId: restore));
    } else {
      await updateProfile(
        _profile.copyWith(
          previousLightThemeId: _profile.themeId,
          themeId: LunaThemeId.midnightPlum,
        ),
      );
    }
  }

  Future<void> setLanguage(String code, {LunaReminderStrings? reminderStrings}) async {
    HapticFeedback.selectionClick();
    if (reminderStrings != null) {
      _reminderStrings = reminderStrings;
    }
    await updateProfile(
      _profile.copyWith(languageCode: code),
      reschedule: true,
    );
  }

  Future<void> toggleTempUnit() async {
    HapticFeedback.selectionClick();
    final next = _profile.tempUnit == TempUnit.celsius
        ? TempUnit.fahrenheit
        : TempUnit.celsius;
    await updateProfile(_profile.copyWith(tempUnit: next));
  }

  /// State 1 action: logs Day 1 at [date] and auto-marks `usualPeriodDays`
  /// consecutive days (preserving any symptoms/moods/notes/BBT on those dates).
  Future<void> startNewPeriod(
    DateTime date, {
    FlowLevel flow = FlowLevel.medium,
  }) async {
    HapticFeedback.mediumImpact();
    final start = dateOnly(date);
    final usual = _prediction.predictedPeriodLength.clamp(2, 10);
    final daysToMark = <PeriodDay>[];
    for (var i = 0; i < usual; i++) {
      final d = addDays(start, i);
      final dayFlow = i == 0
          ? flow
          : (i == usual - 1 ? FlowLevel.light : flow);
      daysToMark.add(PeriodDay(date: d, flow: dayFlow));
      final existing = logFor(d);
      await _db.upsertDailyLog(existing.copyWith(flow: dayFlow));
    }
    await _db.upsertPeriodDays(daysToMark);
    await _syncAndReschedule();
  }

  /// State 2 action: unmarks [date] and clears all remaining consecutive
  /// auto-filled future period days for this cycle (preserving non-flow logs).
  Future<void> endPeriodFrom(DateTime date) async {
    HapticFeedback.lightImpact();
    final start = dateOnly(date);
    final toRemove = <DateTime>[];
    var cursor = start;
    while (_periodMap.containsKey(toIsoDate(cursor))) {
      toRemove.add(cursor);
      final existing = _logMap[toIsoDate(cursor)];
      if (existing != null && existing.flow != null) {
        await _db.upsertDailyLog(existing.copyWith(clearFlow: true));
      }
      cursor = addDays(cursor, 1);
    }
    await _db.deletePeriodDays(toRemove);
    await _syncAndReschedule();
  }

  /// State 3 action: adds strictly 1 extra day at [date] (never a 5-day block).
  Future<void> extendPeriodOneDay(
    DateTime date, {
    FlowLevel flow = FlowLevel.light,
  }) async {
    HapticFeedback.lightImpact();
    final d = dateOnly(date);
    await _db.upsertPeriodDay(PeriodDay(date: d, flow: flow));
    final existing = logFor(d);
    await _db.upsertDailyLog(existing.copyWith(flow: flow));
    await _syncAndReschedule();
  }

  Future<void> togglePeriodDay(DateTime date, {FlowLevel flow = FlowLevel.medium}) async {
    HapticFeedback.lightImpact();
    final key = toIsoDate(date);
    if (_periodMap.containsKey(key)) {
      await _db.deletePeriodDay(date);
      final existingLog = _logMap[key];
      if (existingLog != null && existingLog.flow != null) {
        await _db.upsertDailyLog(existingLog.copyWith(clearFlow: true));
      }
    } else {
      await _db.upsertPeriodDay(PeriodDay(date: dateOnly(date), flow: flow));
      final existingLog = logFor(date);
      await _db.upsertDailyLog(existingLog.copyWith(flow: flow));
    }
    await _syncAndReschedule();
  }

  Future<void> saveDailyLog(DailyLog log) async {
    HapticFeedback.lightImpact();
    final cleanDate = dateOnly(log.date);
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
    await _db.upsertDailyLog(normalized);

    // Keep period_days table synchronized whenever flow is logged or cleared.
    if (normalized.flow != null) {
      await _db.upsertPeriodDay(PeriodDay(date: cleanDate, flow: normalized.flow!));
    } else if (_periodMap.containsKey(toIsoDate(cleanDate))) {
      await _db.deletePeriodDay(cleanDate);
    }

    await _syncAndReschedule();
  }

  Future<void> addLhTest(LhTest test) async {
    HapticFeedback.mediumImpact();
    await _db.insertLhTest(test);
    _lhTests = await _db.loadLhTests();
    _rebuildIndexesAndPredictions();
    await _notifications.rescheduleReminders(
      profile: _profile,
      prediction: _prediction,
      strings: _reminderStrings,
    );
    notifyListeners();
  }

  Future<void> updateLhTest(LhTest test) async {
    await _db.updateLhTest(test);
    _lhTests = await _db.loadLhTests();
    _rebuildIndexesAndPredictions();
    await _notifications.rescheduleReminders(
      profile: _profile,
      prediction: _prediction,
      strings: _reminderStrings,
    );
    notifyListeners();
  }

  Future<void> deleteLhTest(LhTest test) async {
    if (test.id == null) return;
    await _db.deleteLhTest(test.id!);
    if (test.imagePath != null) {
      try {
        final f = File(test.imagePath!);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    _lhTests = await _db.loadLhTests();
    _rebuildIndexesAndPredictions();
    notifyListeners();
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

  Future<void> saveCycleReflection(CycleReflection reflection) async {
    HapticFeedback.selectionClick();
    await _db.upsertCycleReflection(reflection);
    _reflections = await _db.loadCycleReflections();
    _reflectionMap = {for (final r in _reflections) toIsoDate(r.cycleStart): r};
    notifyListeners();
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
