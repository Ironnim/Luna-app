import 'package:flutter_test/flutter_test.dart';
import 'package:luna/models/models.dart';
import 'package:luna/services/cycle_engine.dart';
import 'package:luna/services/security_service.dart';

void main() {
  List<PeriodDay> span(DateTime start, int days, {FlowLevel flow = FlowLevel.medium}) {
    return List.generate(days, (i) => PeriodDay(date: addDays(start, i), flow: flow));
  }

  group('CycleEngine.groupPeriodDays', () {
    test('groups contiguous days and bridges a 1-day missing gap', () {
      final d0 = DateTime.utc(2026, 1, 1);
      final input = [
        PeriodDay(date: d0, flow: FlowLevel.light),
        PeriodDay(date: addDays(d0, 1), flow: FlowLevel.heavy),
        // Skip day 2 intentionally
        PeriodDay(date: addDays(d0, 3), flow: FlowLevel.medium),
        PeriodDay(date: addDays(d0, 4), flow: FlowLevel.light),
        ...span(addDays(d0, 28), 5),
      ];
      final grouped = CycleEngine.groupPeriodDays(input);
      expect(grouped.length, 2);
      expect(grouped.first.start, d0);
      expect(grouped.first.end, addDays(d0, 4));
      expect(grouped[1].start, addDays(d0, 28));
    });

    test('ignores isolated single-day spotting when real periods exist', () {
      final d0 = DateTime.utc(2026, 1, 1);
      final input = [
        ...span(d0, 5),
        PeriodDay(date: addDays(d0, 14), flow: FlowLevel.spotting),
        ...span(addDays(d0, 28), 5),
      ];
      final grouped = CycleEngine.groupPeriodDays(input);
      expect(grouped.length, 2);
      expect(grouped[0].start, d0);
      expect(grouped[1].start, addDays(d0, 28));
    });
  });

  group('CycleEngine.predict', () {
    test('calculates rolling cycle averages and standard ovulation window', () {
      final s1 = DateTime.utc(2026, 1, 1);
      final s2 = DateTime.utc(2026, 1, 29); // 28d
      final s3 = DateTime.utc(2026, 2, 26); // 28d
      final s4 = DateTime.utc(2026, 3, 27); // 29d

      final pred = CycleEngine.predict(
        profile: const UserProfile(defaultCycleLength: 28, defaultPeriodLength: 5),
        periodDays: [...span(s1, 5), ...span(s2, 5), ...span(s3, 5), ...span(s4, 5)],
        dailyLogs: const [],
        lhTests: const [],
        referenceDate: DateTime.utc(2026, 4, 2),
      );

      expect(pred.historicalCycles.length, 3);
      expect(pred.isIrregular, isFalse);
      expect(pred.predictedCycleLength, 29); // recency-weighted [28, 28, 29] -> 28.5 -> 29
      expect(pred.predictedPeriodLength, 5);
      expect(pred.ovulationSource, OvulationSource.predicted);
      expect(pred.predictedNextPeriodStart, addDays(s4, 29));
      expect(pred.ovulationDate, addDays(pred.predictedNextPeriodStart, -14));
      expect(pred.fertileStart, addDays(pred.ovulationDate, -5));
      expect(pred.fertileEnd, addDays(pred.ovulationDate, 1));
    });

    test('flags irregular cycles and widens fertile window buffer', () {
      final s1 = DateTime.utc(2026, 1, 1);
      final s2 = DateTime.utc(2026, 1, 20); // 19d -> irregular (<21)
      final s3 = DateTime.utc(2026, 3, 1);  // 40d -> irregular (>35)
      final s4 = DateTime.utc(2026, 3, 29); // 28d

      final pred = CycleEngine.predict(
        profile: const UserProfile(),
        periodDays: [...span(s1, 4), ...span(s2, 5), ...span(s3, 4), ...span(s4, 5)],
        dailyLogs: const [],
        lhTests: const [],
        referenceDate: DateTime.utc(2026, 4, 5),
      );

      expect(pred.isIrregular, isTrue);
      expect(pred.historicalCycles[0].isIrregular, isTrue);
      expect(pred.historicalCycles[1].isIrregular, isTrue);
      expect(pred.historicalCycles[2].isIrregular, isFalse);
      expect(daysBetween(pred.fertileStart, pred.ovulationDate), 6); // widened ±1d
      expect(daysBetween(pred.ovulationDate, pred.fertileEnd), 2);
    });

    test('Peak LH surge overrides predicted ovulation to peakDate + 1 day', () {
      final start = DateTime.utc(2026, 5, 1);
      final peakDay = DateTime.utc(2026, 5, 17); // late surge (CD 17)
      final lh = LhTest(
        id: 1,
        date: peakDay,
        recordedAt: DateTime.utc(2026, 5, 17, 11, 30),
        tcRatio: 1.42,
        autoRatio: 1.42,
        controlIntensity: 0.5,
        testIntensity: 0.71,
        tag: LhTag.peak,
      );

      final pred = CycleEngine.predict(
        profile: const UserProfile(defaultCycleLength: 28, defaultLutealLength: 14),
        periodDays: span(start, 5),
        dailyLogs: const [],
        lhTests: [lh],
        referenceDate: DateTime.utc(2026, 5, 18),
      );

      expect(pred.ovulationSource, OvulationSource.peakLhOverride);
      expect(pred.ovulationDate, addDays(peakDay, 1));
      expect(pred.predictedNextPeriodStart, addDays(peakDay, 15));
    });

    test('BBT 3-over-6 rule detects thermal shift and computes coverline', () {
      final start = DateTime.utc(2026, 6, 1);
      final baseline = [36.22, 36.28, 36.18, 36.25, 36.20, 36.30]; // max = 36.30
      final shifted = [36.44, 36.49, 36.56]; // all >= 36.40, 3rd >= 36.50
      final logs = <DailyLog>[
        for (var i = 0; i < baseline.length; i++)
          DailyLog(date: addDays(start, 8 + i), bbtCelsius: baseline[i]),
        for (var i = 0; i < shifted.length; i++)
          DailyLog(date: addDays(start, 14 + i), bbtCelsius: shifted[i]),
      ];

      final shift = CycleEngine.detectBbtShift(logs, afterDate: addDays(start, 4));
      expect(shift, isNotNull);
      expect(shift!.shiftStart, addDays(start, 14));
      expect(shift.ovulationEstimate, addDays(start, 13));
      expect(shift.coverlineCelsius, closeTo(36.35, 0.001));

      final pred = CycleEngine.predict(
        profile: const UserProfile(defaultCycleLength: 28, defaultLutealLength: 14),
        periodDays: span(start, 5),
        dailyLogs: logs,
        lhTests: const [],
        referenceDate: addDays(start, 18),
      );
      expect(pred.ovulationSource, OvulationSource.bbtShiftOverride);
      expect(pred.ovulationDate, addDays(start, 13));
      expect(pred.coverlineCelsius, closeTo(36.35, 0.001));
    });

    test('combines aligned Peak LH and BBT shift into confirmed ovulation', () {
      final start = DateTime.utc(2026, 7, 1);
      final logs = <DailyLog>[
        for (var i = 0; i < 6; i++)
          DailyLog(date: addDays(start, 8 + i), bbtCelsius: 36.20 + (i % 2) * 0.05),
        DailyLog(date: addDays(start, 14), bbtCelsius: 36.42),
        DailyLog(date: addDays(start, 15), bbtCelsius: 36.48),
        DailyLog(date: addDays(start, 16), bbtCelsius: 36.55),
      ];
      final lh = LhTest(
        id: 2,
        date: addDays(start, 13),
        recordedAt: DateTime.utc(2026, 7, 14, 10, 0),
        tcRatio: 1.25,
        autoRatio: 1.25,
        controlIntensity: 0.4,
        testIntensity: 0.5,
        tag: LhTag.peak,
      );

      final pred = CycleEngine.predict(
        profile: const UserProfile(defaultCycleLength: 28, defaultLutealLength: 14),
        periodDays: span(start, 5),
        dailyLogs: logs,
        lhTests: [lh],
        referenceDate: addDays(start, 18),
      );
      expect(pred.ovulationSource, OvulationSource.lhAndBbtConfirmed);
      expect(pred.ovulationDate, addDays(start, 14));
    });
  });

  group('Pregnancy & Hormone Curve', () {
    test('computes gestational weeks, trimester, and Naegele due date', () {
      final lmp = DateTime.utc(2026, 1, 1);
      final status = CycleEngine.computePregnancy(
        profile: UserProfile(lmpDate: lmp, mode: AppMode.pregnancy),
        referenceDate: addDays(lmp, 140), // 20w 0d
      );
      expect(status.weeks, 20);
      expect(status.daysRemainder, 0);
      expect(status.trimester, 2);
      expect(status.dueDate, addDays(lmp, 280));
      expect(status.daysRemaining, 140);
      expect(status.progress, closeTo(0.5, 0.001));
    });

    test('hormone curve LH peak aligns near ovulation day', () {
      final pts = CycleEngine.buildHormoneCurve(cycleLength: 28, ovulationDay: 14);
      final peak = pts.reduce((a, b) => a.lh > b.lh ? a : b);
      expect(peak.cycleDay, inInclusiveRange(12.5, 14.5));
      expect(peak.lh, greaterThan(0.85));
    });
  });

  group('SecurityService', () {
    test('hashes PINs with unique salts and verifies accurately', () {
      final s1 = SecurityService.generateSalt();
      final s2 = SecurityService.generateSalt();
      expect(s1, isNot(equals(s2)));
      final hash = SecurityService.hashPin('2580', s1);
      expect(SecurityService.verifyPin(pin: '2580', salt: s1, expectedHash: hash), isTrue);
      expect(SecurityService.verifyPin(pin: '1234', salt: s1, expectedHash: hash), isFalse);
      expect(SecurityService.verifyPin(pin: '2580', salt: s2, expectedHash: hash), isFalse);
    });
  });

  group('Smart Period 3-state logic', () {
    test('detects State 1 (startNew), State 2 (activePeriod), and State 3 (extendOneDay)', () {
      final day1 = DateTime.utc(2026, 8, 1);
      final existing = span(day1, 5); // Aug 1..5

      // State 1: Neither Aug 10 nor Aug 9 is a period day.
      final s1 = CycleEngine.periodActionState(
        selectedDate: DateTime.utc(2026, 8, 10),
        periodDays: existing,
        usualPeriodDays: 5,
      );
      expect(s1.state, SmartPeriodState.startNew);
      expect(s1.usualDays, 5);

      // State 2: Aug 2 is Day 2 of 5.
      final s2 = CycleEngine.periodActionState(
        selectedDate: DateTime.utc(2026, 8, 2),
        periodDays: existing,
        usualPeriodDays: 5,
      );
      expect(s2.state, SmartPeriodState.activePeriod);
      expect(s2.dayNumber, 2);
      expect(s2.totalDays, 5);

      // State 3: Aug 6 is not marked, but yesterday (Aug 5) IS marked.
      final s3 = CycleEngine.periodActionState(
        selectedDate: DateTime.utc(2026, 8, 6),
        periodDays: existing,
        usualPeriodDays: 5,
      );
      expect(s3.state, SmartPeriodState.extendOneDay);
      expect(s3.dayNumber, 6);
    });
  });

  group('Patterns & deviation reflection', () {
    test('detects recurring pre-period symptoms and cycle deviation >= 4 days', () {
      final s1 = DateTime.utc(2026, 1, 1);
      final s2 = DateTime.utc(2026, 1, 29); // 28d
      final s3 = DateTime.utc(2026, 2, 26); // 28d
      final s4 = DateTime.utc(2026, 4, 2);  // 35d (+7d deviation!)

      final periodDays = [
        ...span(s1, 5),
        ...span(s2, 5),
        ...span(s3, 5),
        ...span(s4, 5),
      ];
      final logs = [
        DailyLog(date: addDays(s2, -1), symptoms: const ['Cramps']),
        DailyLog(date: addDays(s3, -2), symptoms: const ['Cramps', 'Headache']),
        DailyLog(date: addDays(s4, -1), symptoms: const ['Cramps']),
      ];

      final pred = CycleEngine.predict(
        profile: const UserProfile(),
        periodDays: periodDays,
        dailyLogs: logs,
        lhTests: const [],
        referenceDate: addDays(s4, 6),
      );

      final patterns = CycleEngine.analyzePatterns(
        prediction: pred,
        dailyLogs: logs,
        lhTests: const [],
      );
      expect(patterns, isNotEmpty);
      expect(patterns.first.kind, CyclePatternKind.prePeriodSymptoms);
      expect(patterns.first.symptoms, contains('Cramps'));
      expect(patterns.first.count, 3);

      final deviation = CycleEngine.detectLatestDeviation(pred);
      expect(deviation, isNotNull);
      expect(deviation!.kind, CycleDeviationKind.cycleLength);
      expect(deviation.actualDays, 35);
      expect(deviation.usualDays, 28);
      expect(deviation.diffDays, 7);
    });

    test('returns null deviation when latest cycle is within 3 days of usual', () {
      final s1 = DateTime.utc(2026, 1, 1);
      final s2 = DateTime.utc(2026, 1, 29); // 28d
      final s3 = DateTime.utc(2026, 2, 26); // 28d
      final s4 = DateTime.utc(2026, 3, 28); // 30d (+2d)

      final pred = CycleEngine.predict(
        profile: const UserProfile(),
        periodDays: [...span(s1, 5), ...span(s2, 5), ...span(s3, 5), ...span(s4, 5)],
        dailyLogs: const [],
        lhTests: const [],
        referenceDate: addDays(s4, 6),
      );
      expect(CycleEngine.detectLatestDeviation(pred), isNull);
    });
  });
}
