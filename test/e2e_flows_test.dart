import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luna/data/app_state.dart';
import 'package:luna/data/luna_database.dart';
import 'package:luna/l10n/app_localizations.dart';
import 'package:luna/l10n/l10n_helpers.dart';
import 'package:luna/main.dart';
import 'package:luna/models/models.dart';
import 'package:luna/screens/calendar_screen.dart';
import 'package:luna/screens/charts_screen.dart';
import 'package:luna/screens/home_screen.dart';
import 'package:luna/screens/settings_screen.dart';
import 'package:luna/screens/tests_screen.dart';
import 'package:luna/services/backup_service.dart';
import 'package:luna/services/cycle_engine.dart';
import 'package:luna/theme/luna_theme.dart';
import 'package:luna/widgets/luna_empty_state.dart';

class _InMemoryLunaDb implements LunaDatabase {
  UserProfile profile = const UserProfile(
    displayName: '',
    onboardingDone: true,
    themeId: LunaThemeId.pinkCoral,
  );
  List<PeriodDay> periods = [];
  List<DailyLog> logs = [];
  List<LhTest> tests = [];
  List<CycleReflection> reflections = [];
  bool failNextWrite = false;

  void _checkFail() {
    if (failNextWrite) {
      failNextWrite = false;
      throw Exception('Simulated disk write failure');
    }
  }

  @override
  Future<UserProfile> loadProfile() async => profile;

  @override
  Future<void> saveProfile(UserProfile next) async {
    _checkFail();
    profile = next;
  }

  @override
  Future<List<PeriodDay>> loadPeriodDays() async => List.of(periods);

  @override
  Future<void> upsertPeriodDay(PeriodDay day) async {
    _checkFail();
    periods.removeWhere((p) => toIsoDate(p.date) == toIsoDate(day.date));
    periods.add(day);
  }

  @override
  Future<void> upsertPeriodDays(List<PeriodDay> days) async {
    _checkFail();
    for (final d in days) {
      periods.removeWhere((p) => toIsoDate(p.date) == toIsoDate(d.date));
      periods.add(d);
    }
  }

  @override
  Future<void> deletePeriodDay(DateTime date) async {
    _checkFail();
    periods.removeWhere((p) => toIsoDate(p.date) == toIsoDate(date));
  }

  @override
  Future<void> deletePeriodDays(List<DateTime> dates) async {
    _checkFail();
    final keys = dates.map(toIsoDate).toSet();
    periods.removeWhere((p) => keys.contains(toIsoDate(p.date)));
  }

  @override
  Future<List<DailyLog>> loadDailyLogs() async => List.of(logs);

  @override
  Future<void> upsertDailyLog(DailyLog log) async {
    _checkFail();
    logs.removeWhere((l) => toIsoDate(l.date) == toIsoDate(log.date));
    if (log.hasAnyData) logs.add(log);
  }

  @override
  Future<void> upsertDailyLogs(List<DailyLog> nextLogs) async {
    _checkFail();
    for (final l in nextLogs) {
      logs.removeWhere((x) => toIsoDate(x.date) == toIsoDate(l.date));
      if (l.hasAnyData) logs.add(l);
    }
  }

  @override
  Future<List<LhTest>> loadLhTests() async => List.of(tests);

  @override
  Future<int> insertLhTest(LhTest test) async {
    _checkFail();
    final nextId = tests.isEmpty
        ? 1
        : (tests.map((t) => t.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);
    tests.add(test.copyWith(id: nextId));
    return nextId;
  }

  @override
  Future<void> updateLhTest(LhTest test) async {
    _checkFail();
    final idx = tests.indexWhere((t) => t.id == test.id);
    if (idx >= 0) tests[idx] = test;
  }

  @override
  Future<void> deleteLhTest(int id) async {
    _checkFail();
    tests.removeWhere((t) => t.id == id);
  }

  @override
  Future<List<CycleReflection>> loadCycleReflections() async =>
      List.of(reflections);

  @override
  Future<void> upsertCycleReflection(CycleReflection reflection) async {
    _checkFail();
    reflections.removeWhere(
      (r) => toIsoDate(r.cycleStart) == toIsoDate(reflection.cycleStart),
    );
    if (reflection.tags.isNotEmpty || reflection.note.trim().isNotEmpty) {
      reflections.add(reflection);
    }
  }

  @override
  Future<void> replaceAllData({
    required UserProfile profile,
    required List<PeriodDay> periodDays,
    required List<DailyLog> dailyLogs,
    required List<LhTest> lhTests,
    required List<CycleReflection> reflections,
  }) async {
    _checkFail();
    this.profile = profile;
    periods = List.of(periodDays);
    logs = List.of(dailyLogs);
    tests = [
      for (var i = 0; i < lhTests.length; i++) lhTests[i].copyWith(id: i + 1),
    ];
    this.reflections = List.of(reflections);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Widget wrapApp(
    AppState state,
    Widget child, {
    String lang = 'en',
    bool disableAnimations = false,
  }) {
    return MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 780),
        devicePixelRatio: 1.0,
        disableAnimations: disableAnimations,
      ),
      child: MaterialApp(
        locale: Locale(lang),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: lunaLocalizationsDelegates,
        theme: state.palette.toThemeData(),
        home: Scaffold(body: child),
      ),
    );
  }

  Future<AppState> makeState(_InMemoryLunaDb db) async {
    final state = AppState(database: db);
    await state.initialize();
    return state;
  }

  group('E2E Journey 1: Empty State -> First Period -> Smart Period 3-State Flow', () {
    testWidgets('walks through empty state, Day 1 auto-mark, Day 3 ended, and Day 3 +1d', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final today = todayDate();
      final db = _InMemoryLunaDb();
      final state = await makeState(db);

      await tester.pumpWidget(
        wrapApp(
          state,
          ListenableBuilder(
            listenable: state,
            builder: (_, _) => HomeScreen(state: state, onOpenTab: (_) {}),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));

      // Fresh user sees empty state inside curve slot with clear Log Period CTA.
      expect(find.byKey(const ValueKey('home-curve-empty')), findsOneWidget);
      expect(find.byKey(const ValueKey('empty-home-log-period-btn')), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Tap "Log Period" from empty state -> State 1 auto-marks 5 usual days.
      await tester.tap(find.byKey(const ValueKey('empty-home-log-period-btn')));
      await tester.pump(const Duration(milliseconds: 350));

      expect(state.periodDays.length, 5);
      expect(state.smartPeriodStatus(today).state, SmartPeriodState.activePeriod);
      expect(find.byKey(const ValueKey('home-curve-empty')), findsNothing);

      // Add a non-flow symptom on Day 3, select Day 3 -> State 2 bar appears.
      final day3 = addDays(today, 2);
      await state.saveDailyLog(
        DailyLog(date: day3, flow: FlowLevel.medium, symptoms: const ['Cramps']),
      );
      state.selectDate(day3);
      await tester.pump(const Duration(milliseconds: 250));

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('period-ended-btn')),
        260,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byKey(const ValueKey('smart-period-active')), findsOneWidget);
      expect(find.byKey(const ValueKey('product-timer-chip')), findsOneWidget);

      // Tap "No Bleeding / Ended" on Day 3 -> clears Days 3, 4, 5, keeps Day 1-2 & symptom.
      await tester.tap(find.byKey(const ValueKey('period-ended-btn')));
      await tester.pump(const Duration(milliseconds: 300));

      expect(state.periodDays.length, 2);
      expect(state.logFor(day3).flow, isNull);
      expect(state.logFor(day3).symptoms, contains('Cramps'));
      expect(state.smartPeriodStatus(day3).state, SmartPeriodState.extendOneDay);
      expect(find.byKey(const ValueKey('smart-period-extend')), findsOneWidget);

      // Tap "Still Bleeding? +1 Day" -> adds strictly 1 day (Day 3 only).
      await tester.tap(find.byKey(const ValueKey('smart-period-extend')));
      await tester.pump(const Duration(milliseconds: 300));

      expect(state.periodDays.length, 3);
      expect(state.periodFor(day3), isNotNull);
      expect(state.periodFor(addDays(day3, 1)), isNull);
      expect(tester.takeException(), isNull);
    });
  });

  group('E2E Journey 2: Backup Export -> Clear State -> Restore Round-Trip', () {
    test('round-trips all user data losslessly, preserves device lock, and rejects malformed JSON', () async {
      final today = todayDate();
      final db = _InMemoryLunaDb()
        ..profile = const UserProfile(
          displayName: 'Ananya',
          mode: AppMode.ttc,
          themeId: LunaThemeId.softSage,
          previousLightThemeId: LunaThemeId.softSage,
          languageCode: 'gu',
          tempUnit: TempUnit.fahrenheit,
          defaultCycleLength: 29,
          defaultPeriodLength: 5,
          defaultLutealLength: 13,
          onboardingDone: true,
          pinHash: 'origHash',
          pinSalt: 'origSalt',
          biometricEnabled: true,
          reminderRestockEnabled: false,
          reminderBbtEnabled: true,
          reminderBbtHour: 6,
          reminderBbtMinute: 30,
        )
        ..periods = [
          for (var i = 0; i < 5; i++)
            PeriodDay(date: addDays(today, -34 + i), flow: FlowLevel.medium),
          for (var i = 0; i < 5; i++)
            PeriodDay(date: addDays(today, -5 + i), flow: FlowLevel.heavy),
        ]
        ..logs = [
          DailyLog(
            date: addDays(today, -1),
            flow: FlowLevel.light,
            cervicalMucus: CervicalMucus.eggWhite,
            symptoms: const ['Cramps', 'Headache'],
            moods: const ['Calm'],
            intimacy: IntimacyType.unprotectedSex,
            bbtCelsius: 36.45,
            notes: 'Feeling rested',
          ),
        ]
        ..tests = [
          LhTest(
            id: 42,
            date: addDays(today, -1),
            recordedAt: DateTime.utc(today.year, today.month, today.day, 9, 15),
            tcRatio: 1.28,
            autoRatio: 1.22,
            controlIntensity: 0.62,
            testIntensity: 0.79,
            cPosition: 0.33,
            tPosition: 0.67,
            tag: LhTag.peak,
            notes: 'Strong line',
          ),
        ]
        ..reflections = [
          CycleReflection(
            cycleStart: addDays(today, -34),
            tags: const [LunaReflectionTags.travel, LunaReflectionTags.stress],
            note: 'Long flight',
          ),
        ];

      final state = await makeState(db);
      final exportedJson = state.exportBackupJson(exportedAt: DateTime.utc(2026, 12, 26));

      // Verify Rosava filename prefix and app identifier, plus no secret lock credentials.
      expect(
        BackupService.backupFileName(DateTime.utc(2026, 12, 26)),
        'rosava_backup_2026-12-26.json',
      );
      final decoded = jsonDecode(exportedJson) as Map<String, dynamic>;
      expect(decoded['app'], 'Rosava');
      final rawProfile = (decoded['data'] as Map<String, dynamic>)['profile'] as Map<String, dynamic>;
      expect(rawProfile.containsKey('pin_hash'), isFalse);
      expect(rawProfile.containsKey('pin_salt'), isFalse);
      expect(rawProfile.containsKey('biometric_enabled'), isFalse);

      // Verify legacy Luna backups (luna_backup_*.json with "app": "Luna") remain restorable.
      final legacyLunaJson = jsonEncode(Map<String, dynamic>.of(decoded)..['app'] = 'Luna');
      final legacyParsed = BackupService.parseAndValidate(legacyLunaJson);
      expect(legacyParsed.cycleCount, 2);
      expect(legacyParsed.profile.displayName, 'Ananya');

      // Simulate wiping user data on device (keeping a device-local PIN/biometric).
      await db.replaceAllData(
        profile: const UserProfile(
          onboardingDone: true,
          pinHash: 'devicePin',
          pinSalt: 'deviceSalt',
          biometricEnabled: true,
        ),
        periodDays: const [],
        dailyLogs: const [],
        lhTests: const [],
        reflections: const [],
      );
      final freshState = await makeState(db);
      expect(freshState.periodDays, isEmpty);
      expect(freshState.dailyLogs, isEmpty);
      expect(freshState.lhTests, isEmpty);
      expect(freshState.reflections, isEmpty);

      // Restore parsed backup into wiped state.
      final parsed = BackupService.parseAndValidate(
        exportedJson,
        preserveSecurityFrom: freshState.profile,
      );
      expect(parsed.cycleCount, 2);
      expect(parsed.logCount, 3); // 1 dailyLog + 1 lhTest + 1 reflection

      final ok = await freshState.restoreBackup(parsed);
      expect(ok, isTrue);

      // Assert zero data loss across every field.
      expect(freshState.profile.displayName, 'Ananya');
      expect(freshState.profile.mode, AppMode.ttc);
      expect(freshState.profile.themeId, LunaThemeId.softSage);
      expect(freshState.profile.languageCode, 'gu');
      expect(freshState.profile.tempUnit, TempUnit.fahrenheit);
      expect(freshState.profile.defaultCycleLength, 29);
      expect(freshState.profile.reminderRestockEnabled, isFalse);
      expect(freshState.profile.reminderBbtEnabled, isTrue);
      expect(freshState.profile.reminderBbtHour, 6);
      expect(freshState.profile.reminderBbtMinute, 30);
      // Device-local PIN/biometrics preserved safely.
      expect(freshState.profile.pinHash, 'devicePin');
      expect(freshState.profile.pinSalt, 'deviceSalt');
      expect(freshState.profile.biometricEnabled, isTrue);

      expect(freshState.periodDays.length, 10);
      expect(freshState.dailyLogs.length, 1);
      expect(freshState.dailyLogs.first.notes, 'Feeling rested');
      expect(freshState.dailyLogs.first.bbtCelsius, 36.45);
      expect(freshState.dailyLogs.first.intimacy, IntimacyType.unprotectedSex);
      expect(freshState.dailyLogs.first.symptoms, ['Cramps', 'Headache']);
      expect(freshState.lhTests.length, 1);
      expect(freshState.lhTests.first.tcRatio, 1.28);
      expect(freshState.lhTests.first.tag, LhTag.peak);
      expect(freshState.reflections.length, 1);
      expect(freshState.reflections.first.tags, containsAll(['travel', 'stress']));

      // Reject malformed / invalid backups gracefully.
      expect(() => BackupService.parseAndValidate(''), throwsA(isA<BackupValidationException>()));
      expect(() => BackupService.parseAndValidate('{bad json'), throwsA(isA<BackupValidationException>()));
      expect(
        () => BackupService.parseAndValidate('{"app":"Other","schemaVersion":1,"data":{}}'),
        throwsA(isA<BackupValidationException>()),
      );
      expect(
        () => BackupService.parseAndValidate('{"app":"Rosava","schemaVersion":99,"data":{}}'),
        throwsA(isA<BackupValidationException>()),
      );
      expect(
        () => BackupService.parseAndValidate(
          jsonEncode({
            'app': 'Rosava',
            'schemaVersion': 1,
            'data': {
              'profile': <String, dynamic>{},
              'periodDays': [{'date': '2026-02-31', 'flow': 'medium'}],
              'dailyLogs': <dynamic>[],
              'lhTests': <dynamic>[],
              'reflections': <dynamic>[],
            },
          }),
        ),
        throwsA(isA<BackupValidationException>()),
      );
    });

    test('30-day backup overdue reminder respects export and dismissal timestamps', () {
      final now = DateTime.utc(2026, 12, 26);
      const never = UserProfile();
      expect(never.isBackupOverdueAt(now), isTrue);

      final recent = never.copyWith(
        lastBackupAtIso: now.subtract(const Duration(days: 10)).toIso8601String(),
      );
      expect(recent.isBackupOverdueAt(now), isFalse);

      final old = never.copyWith(
        lastBackupAtIso: now.subtract(const Duration(days: 35)).toIso8601String(),
      );
      expect(old.isBackupOverdueAt(now), isTrue);

      final dismissed = old.copyWith(
        backupReminderDismissedAtIso: now.subtract(const Duration(days: 5)).toIso8601String(),
      );
      expect(dismissed.isBackupOverdueAt(now), isFalse);
    });

    testWidgets('Settings Backup & Restore UI shows overdue badge, exports, previews, restores, and rejects bad JSON', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = _InMemoryLunaDb()
        ..profile = const UserProfile(displayName: 'Maya', onboardingDone: true)
        ..periods = [
          for (var i = 0; i < 5; i++)
            PeriodDay(date: addDays(todayDate(), -10 + i), flow: FlowLevel.medium),
        ];
      final state = await makeState(db);
      final backupJson = state.exportBackupJson();
      String nextPickedJson = '{corrupt';

      await tester.pumpWidget(
        wrapApp(
          state,
          ListenableBuilder(
            listenable: state,
            builder: (_, _) => SettingsScreen(
              state: state,
              onExportBackup: (_) async => true,
              onPickBackupJson: () async => nextPickedJson,
            ),
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('backup-restore-card')),
        350,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byKey(const ValueKey('backup-overdue-badge')), findsOneWidget);

      // Export clears overdue badge and updates lastBackupAt.
      await tester.tap(find.byKey(const ValueKey('export-backup-btn')));
      await tester.pump(const Duration(milliseconds: 250));
      expect(state.profile.lastBackupAt, isNotNull);
      expect(find.byKey(const ValueKey('backup-overdue-badge')), findsNothing);

      // Corrupt JSON is rejected with snackbar and leaves data intact.
      await tester.tap(find.byKey(const ValueKey('restore-backup-btn')));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const ValueKey('restore-confirm-dialog')), findsNothing);
      expect(state.periodDays.length, 5);

      // Valid JSON shows confirmation preview and restores atomically.
      nextPickedJson = backupJson;
      await tester.tap(find.byKey(const ValueKey('restore-backup-btn')));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const ValueKey('restore-confirm-dialog')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('restore-confirm-btn')));
      await tester.pump(const Duration(milliseconds: 250));
      expect(state.periodDays.length, 5);
      expect(state.profile.displayName, 'Maya');
    });

    test('Optimistic UI updates immediately and rolls back cleanly on DB failure', () async {
      final db = _InMemoryLunaDb();
      final state = await makeState(db);

      // Queue DB write failure and call toggleNightMode.
      db.failNextWrite = true;
      var sawDarkSynchronously = false;
      void listener() {
        if (state.isNightMode) sawDarkSynchronously = true;
      }

      state.addListener(listener);
      final ok = await state.toggleNightMode();
      state.removeListener(listener);

      expect(sawDarkSynchronously, isTrue, reason: 'UI state must update optimistically before disk write finishes');
      expect(ok, isFalse);
      expect(state.isNightMode, isFalse, reason: 'State must roll back cleanly on DB error');
      expect(state.lastStorageError, isNotNull);

      // Also verify Smart Period rollback.
      db.failNextWrite = true;
      final periodOk = await state.startNewPeriod(todayDate());
      expect(periodOk, isFalse);
      expect(state.periodDays, isEmpty);
    });
  });

  group('E2E Journey 3: Theme, Locale, Empty States & Reduced Motion Smoke', () {
    testWidgets('pumps empty & populated screens across Midnight Plum, Soft Sage, Lavender and en/fr/hi/gu without overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final themes = [
        LunaThemeId.midnightPlum,
        LunaThemeId.softSage,
        LunaThemeId.lavender,
      ];
      final locales = ['en', 'fr', 'hi', 'gu'];

      for (final theme in themes) {
        for (final lang in locales) {
          final db = _InMemoryLunaDb()
            ..profile = UserProfile(
              displayName: 'Maya',
              onboardingDone: true,
              themeId: theme,
              previousLightThemeId: theme == LunaThemeId.midnightPlum
                  ? LunaThemeId.pinkCoral
                  : theme,
              languageCode: lang,
            );
          final emptyState = await makeState(db);

          // Cold start skeleton renders cleanly with reduced motion.
          await tester.pumpWidget(
            wrapApp(
              emptyState,
              LunaColdStartSkeleton(palette: emptyState.palette),
              lang: lang,
              disableAnimations: true,
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull, reason: 'Skeleton overflow in $theme/$lang');

          // Home empty
          await tester.pumpWidget(
            wrapApp(
              emptyState,
              HomeScreen(key: ValueKey('e-home-$theme-$lang'), state: emptyState, onOpenTab: (_) {}),
              lang: lang,
              disableAnimations: true,
            ),
          );
          await tester.pump();
          expect(find.byKey(const ValueKey('home-curve-empty')), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'Home empty overflow in $theme/$lang');

          // Calendar empty
          await tester.pumpWidget(
            wrapApp(
              emptyState,
              CalendarScreen(key: ValueKey('e-cal-$theme-$lang'), state: emptyState),
              lang: lang,
              disableAnimations: true,
            ),
          );
          await tester.pump();
          expect(find.byKey(const ValueKey('calendar-empty-card')), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'Calendar empty overflow in $theme/$lang');

          // Charts empty
          await tester.pumpWidget(
            wrapApp(
              emptyState,
              ChartsScreen(key: ValueKey('e-charts-$theme-$lang'), state: emptyState),
              lang: lang,
              disableAnimations: true,
            ),
          );
          await tester.pump();
          expect(find.byKey(const ValueKey('charts-patterns-empty')), findsOneWidget);
          expect(find.byKey(const ValueKey('charts-bbt-empty')), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'Charts empty overflow in $theme/$lang');

          // Tests empty
          await tester.pumpWidget(
            wrapApp(
              emptyState,
              TestsScreen(key: ValueKey('e-tests-$theme-$lang'), state: emptyState),
              lang: lang,
              disableAnimations: true,
            ),
          );
          await tester.pump();
          expect(find.byKey(const ValueKey('tests-empty-card')), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'Tests empty overflow in $theme/$lang');

          // Settings (including Backup & Restore card + overdue badge)
          await tester.pumpWidget(
            wrapApp(
              emptyState,
              SettingsScreen(key: ValueKey('e-set-$theme-$lang'), state: emptyState),
              lang: lang,
              disableAnimations: true,
            ),
          );
          await tester.pump();
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('backup-restore-card')),
            400,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pump();
          expect(tester.takeException(), isNull, reason: 'Settings backup overflow in $theme/$lang');
        }
      }
    });

    testWidgets('Calendar opens directly on today week row, scrolls upward, and jumps back via Today pill', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final refToday = DateTime.utc(2026, 12, 26); // Saturday, row 3 (Sun 20 .. Sat 26)
      final db = _InMemoryLunaDb()
        ..profile = const UserProfile(displayName: 'Maya', onboardingDone: true)
        ..periods = [
          for (var i = 0; i < 5; i++)
            PeriodDay(date: addDays(refToday, -14 + i), flow: FlowLevel.medium),
        ];
      final state = await makeState(db);

      await tester.pumpWidget(
        wrapApp(
          state,
          CalendarScreen(
            key: const ValueKey('cal-scroll-check'),
            state: state,
            referenceToday: refToday,
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();

      final listTop = tester.getTopLeft(find.byKey(const ValueKey('calendar-list'))).dy;
      final todayTop = tester.getTopLeft(find.byKey(const ValueKey('cal-day-2026-12-26'))).dy;
      final sunTop = tester.getTopLeft(find.byKey(const ValueKey('cal-day-2026-12-20'))).dy;
      final nextWeekTop = tester.getTopLeft(find.byKey(const ValueKey('cal-day-2026-12-27'))).dy;

      // Exact top alignment: today's week row (Sun 20 .. Sat 26) starts right at the top of the list.
      expect((sunTop - listTop).abs(), lessThanOrEqualTo(1.5));
      expect((todayTop - listTop).abs(), lessThanOrEqualTo(1.5));
      expect(nextWeekTop, greaterThan(todayTop));
      // January 2027 sits directly below December's short final week.
      expect(find.text('January 2027'), findsOneWidget);
      // Earlier month November 2026 is NOT at the top of the viewport.
      expect(find.byKey(const ValueKey('cal-day-2026-11-15')), findsNothing);

      // Scroll upward into past months — November 2026 becomes visible and Today pill activates.
      await tester.drag(find.byKey(const ValueKey('calendar-list')), const Offset(0, 420));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);

      final todayBtn = find.byKey(const ValueKey('calendar-today-btn'));
      expect(todayBtn, findsOneWidget);
      await tester.tap(todayBtn);
      await tester.pumpAndSettle();

      // Tapping Today returns right back to today's week row at the top edge.
      final returnedTop = tester.getTopLeft(find.byKey(const ValueKey('cal-day-2026-12-26'))).dy;
      expect((returnedTop - listTop).abs(), lessThanOrEqualTo(1.5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('switching Home -> Calendar -> scroll away -> Home -> Calendar lands on DateTime.now() week', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = todayDate();
      final todayIso = toIsoDate(now);
      final db = _InMemoryLunaDb()
        ..profile = const UserProfile(displayName: 'Maya', onboardingDone: true)
        ..periods = [
          for (var i = 0; i < 5; i++)
            PeriodDay(date: addDays(now, -12 + i), flow: FlowLevel.medium),
        ];
      final state = await makeState(db);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 780),
            devicePixelRatio: 1.0,
            disableAnimations: true,
          ),
          child: LunaApp(injectedState: state),
        ),
      );
      await tester.pump();

      // Switch Home -> Calendar.
      await tester.tap(find.text('Calendar').last);
      await tester.pump();

      final listTop1 = tester.getTopLeft(find.byKey(const ValueKey('calendar-list'))).dy;
      final todayTop1 = tester.getTopLeft(find.byKey(ValueKey('cal-day-$todayIso'))).dy;
      expect((todayTop1 - listTop1).abs(), lessThanOrEqualTo(1.5));

      // Scroll far up into an earlier month.
      await tester.drag(find.byKey(const ValueKey('calendar-list')), const Offset(0, 700));
      await tester.pump();

      // Switch back to Home, then back to Calendar -> must land right back on today's week row.
      await tester.tap(find.text('Home').last);
      await tester.pump();
      await tester.tap(find.text('Calendar').last);
      await tester.pump();

      final listTop2 = tester.getTopLeft(find.byKey(const ValueKey('calendar-list'))).dy;
      final todayTop2 = tester.getTopLeft(find.byKey(ValueKey('cal-day-$todayIso'))).dy;
      expect((todayTop2 - listTop2).abs(), lessThanOrEqualTo(1.5));
      expect(tester.takeException(), isNull);
    });
  });
}
