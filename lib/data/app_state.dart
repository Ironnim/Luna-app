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
  DateTime _selectedDate = todayDate();
  late CyclePrediction _prediction;
  late PregnancyStatus _pregnancy;

  bool get loaded => _loaded;
  bool get locked => _locked;
  UserProfile get profile => _profile;
  LunaPalette get palette => LunaPalette.fromId(_profile.themeId);
  List<PeriodDay> get periodDays => _periodDays;
  List<DailyLog> get dailyLogs => _dailyLogs;
  List<LhTest> get lhTests => _lhTests;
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
    _rebuildIndexesAndPredictions();
    _locked = _profile.hasPin || _profile.biometricEnabled;
    _loaded = true;
    notifyListeners();
  }

  void _rebuildIndexesAndPredictions() {
    _periodMap = {for (final p in _periodDays) toIsoDate(p.date): p};
    _logMap = {for (final l in _dailyLogs) toIsoDate(l.date): l};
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
      for (var i = 0; i < periodLength.clamp(2, 10); i++) {
        final d = addDays(start, i);
        if (!d.isAfter(today)) {
          final flow = (i == 0 || i == 1)
              ? FlowLevel.medium
              : (i == periodLength - 1 ? FlowLevel.light : FlowLevel.heavy);
          await _db.upsertPeriodDay(PeriodDay(date: d, flow: flow));
        }
      }
      _periodDays = await _db.loadPeriodDays();
    }

    _rebuildIndexesAndPredictions();
    await _notifications.rescheduleReminders(
      profile: _profile,
      prediction: _prediction,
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
    await updateProfile(_profile.copyWith(themeId: themeId));
  }

  Future<void> toggleTempUnit() async {
    HapticFeedback.selectionClick();
    final next = _profile.tempUnit == TempUnit.celsius
        ? TempUnit.fahrenheit
        : TempUnit.celsius;
    await updateProfile(_profile.copyWith(tempUnit: next));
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
    _periodDays = await _db.loadPeriodDays();
    _dailyLogs = await _db.loadDailyLogs();
    _rebuildIndexesAndPredictions();
    await _notifications.rescheduleReminders(
      profile: _profile,
      prediction: _prediction,
    );
    notifyListeners();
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

    _dailyLogs = await _db.loadDailyLogs();
    _periodDays = await _db.loadPeriodDays();
    _rebuildIndexesAndPredictions();
    await _notifications.rescheduleReminders(
      profile: _profile,
      prediction: _prediction,
    );
    notifyListeners();
  }

  Future<void> addLhTest(LhTest test) async {
    HapticFeedback.mediumImpact();
    await _db.insertLhTest(test);
    _lhTests = await _db.loadLhTests();
    _rebuildIndexesAndPredictions();
    await _notifications.rescheduleReminders(
      profile: _profile,
      prediction: _prediction,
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

  String timeAwareGreeting([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    final prefix = hour < 12
        ? 'Good morning'
        : (hour < 17 ? 'Good afternoon' : 'Good evening');
    final name = _profile.displayName.trim();
    return name.isEmpty ? prefix : '$prefix, $name';
  }
}
