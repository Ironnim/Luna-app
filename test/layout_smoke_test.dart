import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luna/data/app_state.dart';
import 'package:luna/data/luna_database.dart';
import 'package:luna/models/models.dart';
import 'package:luna/screens/calendar_screen.dart';
import 'package:luna/screens/charts_screen.dart';
import 'package:luna/screens/home_screen.dart';
import 'package:luna/screens/onboarding_screen.dart';
import 'package:luna/screens/settings_screen.dart';
import 'package:luna/screens/tests_screen.dart';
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

  @override
  Future<void> deleteLhTest(int id) async => tests.removeWhere((t) => t.id == id);

  @override
  Future<void> deletePeriodDay(DateTime date) async =>
      periods.removeWhere((p) => toIsoDate(p.date) == toIsoDate(date));

  @override
  Future<int> insertLhTest(LhTest test) async {
    tests.add(test.copyWith(id: tests.length + 1));
    return tests.length;
  }

  @override
  Future<List<DailyLog>> loadDailyLogs() async => logs;

  @override
  Future<List<LhTest>> loadLhTests() async => tests;

  @override
  Future<List<PeriodDay>> loadPeriodDays() async => periods;

  @override
  Future<UserProfile> loadProfile() async => profile;

  @override
  Future<void> saveProfile(UserProfile p) async => profile = p;

  @override
  Future<void> updateLhTest(LhTest test) async {}

  @override
  Future<void> upsertDailyLog(DailyLog log) async => logs.add(log);

  @override
  Future<void> upsertPeriodDay(PeriodDay day) async => periods.add(day);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<AppState> makeState({
    AppMode mode = AppMode.trackCycle,
    LunaThemeId theme = LunaThemeId.pinkCoral,
    bool hasPin = false,
  }) async {
    final db = _FakeDb();
    db.profile = db.profile.copyWith(
      mode: mode,
      themeId: theme,
      pinHash: hasPin ? 'abc' : null,
      pinSalt: hasPin ? 'salt' : null,
    );
    final state = AppState(database: db);
    await state.initialize();
    return state;
  }

  Widget wrap(AppState state, Widget child) {
    return MaterialApp(
      theme: state.palette.toThemeData(),
      home: Scaffold(body: child),
    );
  }

  testWidgets('all core screens render cleanly at 360x780 without overflow', (tester) async {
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

    final darkState = await makeState(theme: LunaThemeId.midnightPlum);
    await tester.pumpWidget(wrap(darkState, OnboardingScreen(state: darkState)));
    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.takeException(), isNull, reason: 'Onboarding overflow');

    await tester.pumpWidget(wrap(darkState, CalendarScreen(state: darkState)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull, reason: 'Calendar overflow');

    await tester.pumpWidget(wrap(darkState, ChartsScreen(state: darkState)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull, reason: 'Charts overflow');

    await tester.pumpWidget(wrap(darkState, TestsScreen(state: darkState)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull, reason: 'Tests overflow');

    await tester.pumpWidget(wrap(darkState, SettingsScreen(state: darkState)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull, reason: 'Settings overflow');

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

    // Slide 1: Welcome
    expect(find.text('Meet Luna'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Slide 1 overflow');
    await tester.tap(find.text("Let's begin"));
    await settleFrames();

    // Slide 2: Name
    expect(find.text('Name or nickname'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Slide 2 overflow');
    await tester.enterText(find.byType(TextField), 'Maya');
    await settleFrames();
    expect(find.textContaining('Maya'), findsWidgets);
    await tester.tap(find.text('Continue'));
    await settleFrames();

    // Slide 3: Focus (top-to-bottom vertical mode cards)
    final track = tester.getTopLeft(find.text('Track Cycle'));
    final ttc = tester.getTopLeft(find.text('Trying to Conceive (TTC)'));
    final preg = tester.getTopLeft(find.text('Pregnancy'));
    expect(track.dy, lessThan(ttc.dy));
    expect(ttc.dy, lessThan(preg.dy));
    expect(tester.takeException(), isNull, reason: 'Slide 3 overflow');
    await tester.tap(find.text('Continue'));
    await settleFrames();

    // Slide 4: Date bubble
    expect(find.text('Tap to change date'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Slide 4 overflow');
    await tester.tap(find.text('Continue'));
    await settleFrames();

    // Slide 5: Rhythm
    expect(find.text('Cycle length'), findsOneWidget);
    expect(find.text('Start tracking'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Slide 5 overflow');
  });
}
