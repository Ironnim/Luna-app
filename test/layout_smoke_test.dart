import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luna/data/app_state.dart';
import 'package:luna/data/luna_database.dart';
import 'package:luna/l10n/app_localizations.dart';
import 'package:luna/l10n/l10n_helpers.dart';
import 'package:luna/models/models.dart';
import 'package:luna/screens/calendar_screen.dart';
import 'package:luna/screens/charts_screen.dart';
import 'package:luna/screens/home_screen.dart';
import 'package:luna/screens/onboarding_screen.dart';
import 'package:luna/screens/settings_screen.dart';
import 'package:luna/screens/tests_screen.dart';
import 'package:luna/services/cycle_engine.dart';
import 'package:luna/theme/luna_theme.dart';
import 'package:luna/widgets/lock_screen.dart';

class _FakeDb implements LunaDatabase {
  UserProfile profile = const UserProfile(
    displayName: 'Maya',
    onboardingDone: true,
    themeId: LunaThemeId.pinkCoral,
  );
  List<PeriodDay> periods = [
    for (var i = 0; i < 5; i++)
      PeriodDay(date: addDays(todayDate(), -40 + i), flow: FlowLevel.medium),
    for (var i = 0; i < 5; i++)
      PeriodDay(date: addDays(todayDate(), -12 + i), flow: FlowLevel.heavy),
  ];
  List<DailyLog> logs = [
    DailyLog(date: addDays(todayDate(), -2), bbtCelsius: 36.28, moods: const ['Calm']),
    DailyLog(date: addDays(todayDate(), -1), bbtCelsius: 36.32, symptoms: const ['Cramps']),
  ];
  List<LhTest> tests = [
    LhTest(
      id: 1,
      date: todayDate(),
      recordedAt: DateTime.now(),
      tcRatio: 1.15,
      autoRatio: 1.15,
      controlIntensity: 0.5,
      testIntensity: 0.58,
      tag: LhTag.peak,
    ),
  ];
  List<CycleReflection> reflections = [];

  @override
  Future<void> deleteLhTest(int id) async => tests.removeWhere((t) => t.id == id);

  @override
  Future<void> deletePeriodDay(DateTime date) async =>
      periods.removeWhere((p) => toIsoDate(p.date) == toIsoDate(date));

  @override
  Future<void> deletePeriodDays(List<DateTime> dates) async {
    final keys = dates.map(toIsoDate).toSet();
    periods.removeWhere((p) => keys.contains(toIsoDate(p.date)));
  }

  @override
  Future<int> insertLhTest(LhTest test) async {
    tests.add(test.copyWith(id: tests.length + 1));
    return tests.length;
  }

  @override
  Future<List<DailyLog>> loadDailyLogs() async => List.of(logs);

  @override
  Future<List<LhTest>> loadLhTests() async => List.of(tests);

  @override
  Future<List<PeriodDay>> loadPeriodDays() async => List.of(periods);

  @override
  Future<UserProfile> loadProfile() async => profile;

  @override
  Future<List<CycleReflection>> loadCycleReflections() async => List.of(reflections);

  @override
  Future<void> saveProfile(UserProfile p) async => profile = p;

  @override
  Future<void> updateLhTest(LhTest test) async {}

  @override
  Future<void> upsertDailyLog(DailyLog log) async {
    logs.removeWhere((l) => toIsoDate(l.date) == toIsoDate(log.date));
    if (log.hasAnyData) logs.add(log);
  }

  @override
  Future<void> upsertPeriodDay(PeriodDay day) async {
    periods.removeWhere((p) => toIsoDate(p.date) == toIsoDate(day.date));
    periods.add(day);
  }

  @override
  Future<void> upsertPeriodDays(List<PeriodDay> days) async {
    for (final d in days) {
      await upsertPeriodDay(d);
    }
  }

  @override
  Future<void> upsertCycleReflection(CycleReflection reflection) async {
    reflections.removeWhere(
      (r) => toIsoDate(r.cycleStart) == toIsoDate(reflection.cycleStart),
    );
    if (reflection.tags.isNotEmpty || reflection.note.trim().isNotEmpty) {
      reflections.add(reflection);
    }
  }

  @override
  Future<void> upsertDailyLogs(List<DailyLog> nextLogs) async {
    for (final l in nextLogs) {
      await upsertDailyLog(l);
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
    this.profile = profile;
    periods = List.of(periodDays);
    logs = List.of(dailyLogs);
    tests = List.of(lhTests);
    this.reflections = List.of(reflections);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<AppState> makeState({
    AppMode mode = AppMode.trackCycle,
    LunaThemeId theme = LunaThemeId.pinkCoral,
    String lang = 'en',
    bool hasPin = false,
    List<PeriodDay>? customPeriods,
  }) async {
    final db = _FakeDb();
    if (customPeriods != null) db.periods = customPeriods;
    db.profile = db.profile.copyWith(
      mode: mode,
      themeId: theme,
      previousLightThemeId: theme == LunaThemeId.midnightPlum ? LunaThemeId.lavender : theme,
      languageCode: lang,
      pinHash: hasPin ? 'abc' : null,
      pinSalt: hasPin ? 'salt' : null,
    );
    final state = AppState(database: db);
    await state.initialize();
    return state;
  }

  Widget wrap(AppState state, Widget child, {String lang = 'en'}) {
    return MaterialApp(
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: lunaLocalizationsDelegates,
      theme: state.palette.toThemeData(),
      home: Scaffold(body: child),
    );
  }

  test('AppState Smart Period actions: Day 1 auto-mark, early ended clears future, Day N+1 adds strictly 1 day', () async {
    final d = todayDate();
    final state = await makeState(customPeriods: []);

    // State 1 -> logs Day 1 + auto-marks 5 usual days
    expect(state.smartPeriodStatus(d).state, SmartPeriodState.startNew);
    await state.startNewPeriod(d);
    expect(state.periodDays.length, 5);

    // Preserve a symptom logged on Day 3 before ending early from Day 3
    final day3 = addDays(d, 2);
    await state.saveDailyLog(
      DailyLog(date: day3, flow: FlowLevel.medium, symptoms: const ['Cramps']),
    );
    expect(state.smartPeriodStatus(day3).state, SmartPeriodState.activePeriod);
    expect(state.smartPeriodStatus(day3).dayNumber, 3);

    // State 2 -> "No Bleeding / Ended" clears Day 3, Day 4, Day 5 while keeping Day 1..2 & symptom
    await state.endPeriodFrom(day3);
    expect(state.periodDays.length, 2);
    expect(state.logFor(day3).flow, isNull);
    expect(state.logFor(day3).symptoms, contains('Cramps'));

    // State 3 -> Day 3 (right after Day 2) prompts +1 day and adds strictly 1 day
    expect(state.smartPeriodStatus(day3).state, SmartPeriodState.extendOneDay);
    await state.extendPeriodOneDay(day3);
    expect(state.periodDays.length, 3);
    expect(state.periodFor(addDays(day3, 1)), isNull);
  });

  test('AppState toggleNightMode remembers previous light theme', () async {
    final state = await makeState(theme: LunaThemeId.softSage);
    expect(state.isNightMode, isFalse);

    await state.toggleNightMode();
    expect(state.profile.themeId, LunaThemeId.midnightPlum);
    expect(state.isNightMode, isTrue);

    await state.toggleNightMode();
    expect(state.profile.themeId, LunaThemeId.softSage);
    expect(state.isNightMode, isFalse);
  });

  testWidgets('all core screens render cleanly at 360x780 across en/fr/hi/gu without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final mode in AppMode.values) {
      final state = await makeState(mode: mode);
      await tester.pumpWidget(wrap(state, HomeScreen(state: state, onOpenTab: (_) {})));
      await tester.pump(const Duration(milliseconds: 900));
      expect(tester.takeException(), isNull, reason: 'Home overflow in $mode');
    }

    // Active period State 2 + Timer chip check (scroll until Quick Actions is visible)
    final today = todayDate();
    final activePeriodState = await makeState(
      customPeriods: [
        for (var i = 0; i < 5; i++)
          PeriodDay(date: addDays(today, -1 + i), flow: FlowLevel.medium),
      ],
    );
    await tester.pumpWidget(
      wrap(
        activePeriodState,
        HomeScreen(key: const ValueKey('home-s2'), state: activePeriodState, onOpenTab: (_) {}),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('product-timer-chip')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('product-timer-chip')), findsOneWidget);
    expect(find.byKey(const ValueKey('period-ended-btn')), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Home State 2 overflow');

    // Non-period day (State 1) must hide timer chip completely
    final nonPeriodState = await makeState();
    await tester.pumpWidget(
      wrap(
        nonPeriodState,
        HomeScreen(key: const ValueKey('home-s1'), state: nonPeriodState, onOpenTab: (_) {}),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('smart-period-start')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('smart-period-start')), findsOneWidget);
    expect(find.byKey(const ValueKey('product-timer-chip')), findsNothing);
    expect(tester.takeException(), isNull, reason: 'Home State 1 overflow');

    // Check French, Hindi, Gujarati layouts on Home (top + scrolled), Charts (with deviation card), Settings, Calendar, Tests
    for (final lang in ['fr', 'hi', 'gu']) {
      final ls = await makeState(theme: LunaThemeId.lavender, lang: lang);
      await tester.pumpWidget(
        wrap(
          ls,
          HomeScreen(key: ValueKey('home-$lang'), state: ls, onOpenTab: (_) {}),
          lang: lang,
        ),
      );
      await tester.pump(const Duration(milliseconds: 450));
      expect(tester.takeException(), isNull, reason: 'Home top overflow in $lang');
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('smart-period-start')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull, reason: 'Home scrolled overflow in $lang');

      // Include a cycle deviation (>=4 days) to verify reflection card renders cleanly.
      final devState = await makeState(
        theme: LunaThemeId.softSage,
        lang: lang,
        customPeriods: [
          for (var i = 0; i < 5; i++)
            PeriodDay(date: addDays(today, -98 + i), flow: FlowLevel.medium),
          for (var i = 0; i < 5; i++)
            PeriodDay(date: addDays(today, -70 + i), flow: FlowLevel.medium), // 28d
          for (var i = 0; i < 5; i++)
            PeriodDay(date: addDays(today, -42 + i), flow: FlowLevel.medium), // 28d
          for (var i = 0; i < 5; i++)
            PeriodDay(date: addDays(today, -8 + i), flow: FlowLevel.medium),  // 34d (+6d deviation)
        ],
      );
      await tester.pumpWidget(
        wrap(devState, ChartsScreen(key: ValueKey('charts-$lang'), state: devState), lang: lang),
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byKey(const ValueKey('deviation-reflection-card')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Charts overflow in $lang');
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull, reason: 'Charts scrolled overflow in $lang');

      await tester.pumpWidget(
        wrap(ls, SettingsScreen(key: ValueKey('settings-$lang'), state: ls), lang: lang),
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull, reason: 'Settings overflow in $lang');

      await tester.pumpWidget(
        wrap(ls, CalendarScreen(key: ValueKey('cal-$lang'), state: ls), lang: lang),
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull, reason: 'Calendar overflow in $lang');

      await tester.pumpWidget(
        wrap(ls, TestsScreen(key: ValueKey('tests-$lang'), state: ls), lang: lang),
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull, reason: 'Tests overflow in $lang');
    }

    final darkState = await makeState(theme: LunaThemeId.midnightPlum);
    await tester.pumpWidget(wrap(darkState, OnboardingScreen(state: darkState)));
    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.takeException(), isNull, reason: 'Onboarding overflow');

    final lockState = await makeState(hasPin: true);
    await tester.pumpWidget(wrap(lockState, LunaLockScreen(state: lockState)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull, reason: 'LockScreen overflow');
  });

  testWidgets('onboarding slides through steps with top-to-bottom mode cards', (tester) async {
    tester.view.physicalSize = const Size(360, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> settleFrames() async {
      for (var i = 0; i < 16; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    final state = await makeState();
    await tester.pumpWidget(wrap(state, OnboardingScreen(state: state)));
    await settleFrames();

    expect(find.text('Meet Rosava'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Slide 1 overflow');
    await tester.tap(find.text("Let's begin"));
    await settleFrames();

    expect(find.text('Name or nickname'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Slide 2 overflow');
    await tester.enterText(find.byType(TextField), 'Maya');
    await settleFrames();
    expect(find.textContaining('Maya'), findsWidgets);
    await tester.tap(find.text('Continue'));
    await settleFrames();

    final track = tester.getTopLeft(find.text('Track Cycle'));
    final ttc = tester.getTopLeft(find.text('Trying to Conceive (TTC)'));
    final preg = tester.getTopLeft(find.text('Pregnancy'));
    expect(track.dy, lessThan(ttc.dy));
    expect(ttc.dy, lessThan(preg.dy));
    expect(tester.takeException(), isNull, reason: 'Slide 3 overflow');
    await tester.tap(find.text('Continue'));
    await settleFrames();

    expect(find.text('Tap to change date'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Slide 4 overflow');
    await tester.tap(find.text('Continue'));
    await settleFrames();

    expect(find.text('Cycle length'), findsOneWidget);
    expect(find.text('Start tracking'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Slide 5 overflow');
  });
}
