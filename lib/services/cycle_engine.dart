import 'dart:math' as math;
import '../models/models.dart';

class CyclePeriod {
  const CyclePeriod({
    required this.start,
    required this.end,
  });

  final DateTime start;
  final DateTime end;

  int get durationDays => daysBetween(start, end) + 1;
}

class HistoricalCycle {
  const HistoricalCycle({
    required this.start,
    required this.end,
    required this.periodStart,
    required this.periodEnd,
    required this.isIrregular,
    this.confirmedOvulation,
    this.peakLhDate,
    this.bbtOvulationDate,
    this.coverlineCelsius,
  });

  final DateTime start;
  final DateTime end; // inclusive last day before next period
  final DateTime periodStart;
  final DateTime periodEnd;
  final bool isIrregular;
  final DateTime? confirmedOvulation;
  final DateTime? peakLhDate;
  final DateTime? bbtOvulationDate;
  final double? coverlineCelsius;

  int get cycleLength => daysBetween(start, end) + 1;
  int get periodLength => daysBetween(periodStart, periodEnd) + 1;
}

enum OvulationSource {
  predicted,
  peakLhOverride,
  bbtShiftOverride,
  lhAndBbtConfirmed,
}

class CyclePrediction {
  const CyclePrediction({
    required this.periods,
    required this.historicalCycles,
    required this.currentCycleStart,
    required this.predictedCycleLength,
    required this.predictedPeriodLength,
    required this.estimatedLutealLength,
    required this.cycleLengthStdDev,
    required this.isIrregular,
    required this.predictedNextPeriodStart,
    required this.predictedNextPeriodEnd,
    required this.ovulationDate,
    required this.ovulationSource,
    required this.fertileStart,
    required this.fertileEnd,
    required this.coverlineCelsius,
    required this.bbtShiftStart,
    required this.loggedPeriodSet,
    required this.predictedPeriodSet,
    required this.fertileSet,
    required this.ovulationSet,
    required this.futurePeriods,
  });

  final List<CyclePeriod> periods;
  final List<HistoricalCycle> historicalCycles;
  final DateTime currentCycleStart;
  final int predictedCycleLength;
  final int predictedPeriodLength;
  final int estimatedLutealLength;
  final double cycleLengthStdDev;
  final bool isIrregular;
  final DateTime predictedNextPeriodStart;
  final DateTime predictedNextPeriodEnd;
  final DateTime ovulationDate;
  final OvulationSource ovulationSource;
  final DateTime fertileStart;
  final DateTime fertileEnd;
  final double? coverlineCelsius;
  final DateTime? bbtShiftStart;
  final Set<String> loggedPeriodSet;
  final Set<String> predictedPeriodSet;
  final Set<String> fertileSet;
  final Set<String> ovulationSet;
  final List<CyclePeriod> futurePeriods;

  int cycleDayFor(DateTime date) {
    final d = daysBetween(currentCycleStart, date) + 1;
    return d < 1 ? 1 : d;
  }

  CyclePhase phaseFor(DateTime date) {
    final iso = toIsoDate(date);
    if (loggedPeriodSet.contains(iso) || predictedPeriodSet.contains(iso)) {
      return CyclePhase.period;
    }
    if (ovulationSet.contains(iso)) return CyclePhase.ovulation;
    if (fertileSet.contains(iso)) return CyclePhase.fertile;

    // Handle dates after the active predicted cycle seamlessly using modulo projection.
    final diff = daysBetween(currentCycleStart, date);
    if (diff < 0) return CyclePhase.follicular;
    final dayInCycle = (diff % predictedCycleLength) + 1;
    final ovDay = math.max(
      predictedPeriodLength + 1,
      daysBetween(currentCycleStart, ovulationDate) + 1,
    );
    if (dayInCycle <= predictedPeriodLength) return CyclePhase.period;
    if (dayInCycle == ovDay) return CyclePhase.ovulation;
    if (dayInCycle >= ovDay - 5 && dayInCycle <= ovDay + 1) {
      return CyclePhase.fertile;
    }
    if (dayInCycle < ovDay - 5) return CyclePhase.follicular;
    return CyclePhase.luteal;
  }

  int daysUntilNextPeriod(DateTime refDate) =>
      daysBetween(refDate, predictedNextPeriodStart);

  int daysUntilOvulation(DateTime refDate) =>
      daysBetween(refDate, ovulationDate);
}

class HormonePoint {
  const HormonePoint({
    required this.cycleDay,
    required this.estrogen,
    required this.lh,
    required this.progesterone,
    required this.fsh,
  });

  final double cycleDay;
  final double estrogen; // normalized 0..1
  final double lh; // normalized 0..1
  final double progesterone; // normalized 0..1
  final double fsh; // normalized 0..1
}

class BbtShiftResult {
  const BbtShiftResult({
    required this.shiftStart,
    required this.ovulationEstimate,
    required this.coverlineCelsius,
  });

  final DateTime shiftStart;
  final DateTime ovulationEstimate;
  final double coverlineCelsius;
}

class PregnancyStatus {
  const PregnancyStatus({
    required this.lmpDate,
    required this.dueDate,
    required this.gestationalDays,
    required this.weeks,
    required this.daysRemainder,
    required this.daysRemaining,
    required this.trimester,
    required this.progress,
    required this.milestoneTitle,
    required this.milestoneDetail,
  });

  final DateTime lmpDate;
  final DateTime dueDate;
  final int gestationalDays;
  final int weeks;
  final int daysRemainder;
  final int daysRemaining;
  final int trimester;
  final double progress;
  final String milestoneTitle;
  final String milestoneDetail;
}

enum SmartPeriodState {
  startNew,
  activePeriod,
  extendOneDay,
}

class SmartPeriodStatus {
  const SmartPeriodStatus({
    required this.state,
    required this.dayNumber,
    required this.usualDays,
    required this.totalDays,
    this.runStart,
    this.runEnd,
  });

  final SmartPeriodState state;
  final int dayNumber;
  final int usualDays;
  final int totalDays;
  final DateTime? runStart;
  final DateTime? runEnd;
}

enum CyclePatternKind {
  prePeriodSymptoms,
  periodLength,
  steadyLength,
  ovulationTiming,
}

class CyclePattern {
  const CyclePattern({
    required this.kind,
    this.symptoms = const [],
    this.count = 0,
    this.total = 0,
    this.days = 0,
  });

  final CyclePatternKind kind;
  final List<String> symptoms;
  final int count;
  final int total;
  final int days;
}

enum CycleDeviationKind {
  cycleLength,
  periodLength,
}

class CycleDeviation {
  const CycleDeviation({
    required this.cycleStart,
    required this.kind,
    required this.actualDays,
    required this.usualDays,
    required this.diffDays,
  });

  final DateTime cycleStart;
  final CycleDeviationKind kind;
  final int actualDays;
  final int usualDays;
  final int diffDays;
}

class CycleEngine {
  static const int minNormalCycleLength = 21;
  static const int maxNormalCycleLength = 35;
  static const int minBaselineCycle = 18;
  static const int maxBaselineCycle = 60;
  static const double irregularStdDevThreshold = 7.0;
  static const int irregularRangeThreshold = 9;

  /// Groups sorted period days into contiguous periods.
  /// Bridges a single-day unlogged gap inside a bleeding run so brief misses
  /// don't create false 2-day cycles.
  static List<CyclePeriod> groupPeriodDays(Iterable<PeriodDay> periodDays) {
    final active = periodDays
        .map((p) => PeriodDay(date: dateOnly(p.date), flow: p.flow))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    if (active.isEmpty) return const [];

    // Deduplicate by calendar date keeping heavier entry if duplicated.
    final dedup = <String, PeriodDay>{};
    for (final p in active) {
      final k = toIsoDate(p.date);
      final existing = dedup[k];
      if (existing == null || p.flow.index > existing.flow.index) {
        dedup[k] = p;
      }
    }
    final sorted = dedup.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    // Only exclude isolated single-day spotting entries if other days exist.
    final periods = <CyclePeriod>[];
    var runStart = sorted.first.date;
    var runEnd = sorted.first.date;
    var runHasNonSpotting = sorted.first.flow != FlowLevel.spotting;

    for (var i = 1; i < sorted.length; i++) {
      final cur = sorted[i];
      final gap = daysBetween(runEnd, cur.date);
      if (gap <= 2) {
        runEnd = cur.date;
        if (cur.flow != FlowLevel.spotting) runHasNonSpotting = true;
      } else {
        if (runHasNonSpotting || daysBetween(runStart, runEnd) >= 1) {
          periods.add(CyclePeriod(start: runStart, end: runEnd));
        }
        runStart = cur.date;
        runEnd = cur.date;
        runHasNonSpotting = cur.flow != FlowLevel.spotting;
      }
    }
    if (runHasNonSpotting ||
        daysBetween(runStart, runEnd) >= 1 ||
        periods.isEmpty) {
      periods.add(CyclePeriod(start: runStart, end: runEnd));
    }

    return periods;
  }

  /// Standard 3-over-6 symptothermal thermal shift detector (in °C).
  /// Finds the first day where 3 consecutive BBT readings are each at least
  /// +0.10°C above the maximum of the preceding 6 readings, with the 3rd reading
  /// at least +0.20°C above that 6-day baseline.
  static BbtShiftResult? detectBbtShift(
    List<DailyLog> logs, {
    DateTime? afterDate,
    DateTime? beforeDate,
  }) {
    final temps = logs
        .where((l) => l.bbtCelsius != null)
        .where((l) => afterDate == null || !dateOnly(l.date).isBefore(afterDate))
        .where((l) => beforeDate == null || !dateOnly(l.date).isAfter(beforeDate))
        .map((l) => MapEntry(dateOnly(l.date), l.bbtCelsius!))
        .toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    if (temps.length < 9) return null;

    for (var i = 6; i <= temps.length - 3; i++) {
      final prev6 = temps.sublist(i - 6, i);
      // Require the 6 baseline temps and 3 shift temps to be reasonably dense.
      if (daysBetween(prev6.first.key, temps[i].key) > 12) continue;
      if (daysBetween(temps[i].key, temps[i + 2].key) > 4) continue;

      final baselineMax = prev6.map((e) => e.value).reduce(math.max);
      final t1 = temps[i].value;
      final t2 = temps[i + 1].value;
      final t3 = temps[i + 2].value;

      final rule3Over6 = t1 >= baselineMax + 0.095 &&
          t2 >= baselineMax + 0.095 &&
          t3 >= baselineMax + 0.195;
      if (rule3Over6) {
        final shiftStart = temps[i].key;
        final coverline = baselineMax + 0.05;
        return BbtShiftResult(
          shiftStart: shiftStart,
          ovulationEstimate: addDays(shiftStart, -1),
          coverlineCelsius: double.parse(coverline.toStringAsFixed(2)),
        );
      }
    }
    return null;
  }

  /// Recency-weighted average: weight 1 for oldest, weight n for newest.
  static int weightedAverage(List<int> values, int fallback) {
    if (values.isEmpty) return fallback;
    double weightedSum = 0;
    double totalWeight = 0;
    for (var i = 0; i < values.length; i++) {
      final weight = (i + 1).toDouble();
      weightedSum += values[i] * weight;
      totalWeight += weight;
    }
    return (weightedSum / totalWeight).round();
  }

  static double standardDeviation(List<int> values) {
    if (values.length < 2) return 0;
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance =
        values.map((v) => (v - mean) * (v - mean)).reduce((a, b) => a + b) /
            values.length;
    return math.sqrt(variance);
  }

  static CyclePrediction predict({
    required UserProfile profile,
    required List<PeriodDay> periodDays,
    required List<DailyLog> dailyLogs,
    required List<LhTest> lhTests,
    DateTime? referenceDate,
  }) {
    final today = dateOnly(referenceDate ?? todayDate());
    final periods = groupPeriodDays(periodDays);

    // Fallback when no period has been logged yet.
    final fallbackStart =
        profile.lmpDate != null ? dateOnly(profile.lmpDate!) : addDays(today, -12);
    final effectivePeriods = periods.isEmpty
        ? [
            CyclePeriod(
              start: fallbackStart,
              end: addDays(fallbackStart, profile.defaultPeriodLength - 1),
            ),
          ]
        : periods;

    final loggedPeriodSet = <String>{
      for (final p in periodDays) toIsoDate(p.date),
    };

    // Build historical completed cycles.
    final historical = <HistoricalCycle>[];
    final lutealSamples = <int>[];
    for (var i = 0; i < effectivePeriods.length - 1; i++) {
      final cur = effectivePeriods[i];
      final next = effectivePeriods[i + 1];
      final end = addDays(next.start, -1);
      final len = daysBetween(cur.start, end) + 1;
      final isIrreg = len < minNormalCycleLength || len > maxNormalCycleLength;

      final peakInCycle = _findPeakLh(lhTests, cur.start, end);
      final bbtShift = detectBbtShift(
        dailyLogs,
        afterDate: addDays(cur.start, 4),
        beforeDate: end,
      );
      final ov = _resolveOvulation(
        fallback: addDays(next.start, -profile.defaultLutealLength),
        peakLh: peakInCycle,
        bbtShift: bbtShift,
      );

      if (ov.source != OvulationSource.predicted) {
        final lut = daysBetween(ov.date, next.start);
        if (lut >= 10 && lut <= 17) lutealSamples.add(lut);
      }

      historical.add(
        HistoricalCycle(
          start: cur.start,
          end: end,
          periodStart: cur.start,
          periodEnd: cur.end,
          isIrregular: isIrreg,
          confirmedOvulation:
              ov.source == OvulationSource.predicted ? null : ov.date,
          peakLhDate: peakInCycle,
          bbtOvulationDate: bbtShift?.ovulationEstimate,
          coverlineCelsius: bbtShift?.coverlineCelsius,
        ),
      );
    }

    // Use up to last 6 baseline-eligible cycles for rolling predictions.
    final recentLengths = historical
        .map((c) => c.cycleLength)
        .where((l) => l >= minBaselineCycle && l <= maxBaselineCycle)
        .toList();
    final windowLengths = recentLengths.length > 6
        ? recentLengths.sublist(recentLengths.length - 6)
        : recentLengths;

    final predictedCycleLen = weightedAverage(
      windowLengths,
      profile.defaultCycleLength,
    ).clamp(20, 45);

    final recentPeriodDurs = effectivePeriods
        .map((p) => p.durationDays)
        .where((d) => d >= 1 && d <= 12)
        .toList();
    final windowDurs = recentPeriodDurs.length > 6
        ? recentPeriodDurs.sublist(recentPeriodDurs.length - 6)
        : recentPeriodDurs;
    final predictedPeriodLen = weightedAverage(
      windowDurs,
      profile.defaultPeriodLength,
    ).clamp(2, 10);

    final estimatedLutealLen = lutealSamples.isEmpty
        ? profile.defaultLutealLength.clamp(10, 17)
        : weightedAverage(
            lutealSamples.length > 6
                ? lutealSamples.sublist(lutealSamples.length - 6)
                : lutealSamples,
            profile.defaultLutealLength,
          ).clamp(10, 17);

    final stdDev = standardDeviation(windowLengths);
    final lengthRange = windowLengths.length >= 2
        ? (windowLengths.reduce(math.max) - windowLengths.reduce(math.min))
        : 0;
    final anyRecentIrregular = historical
        .skip(math.max(0, historical.length - 6))
        .any((c) => c.isIrregular);
    final isIrregular = anyRecentIrregular ||
        stdDev >= irregularStdDevThreshold ||
        lengthRange >= irregularRangeThreshold;

    final currentStart = effectivePeriods.last.start;
    final baselineNextPeriod = addDays(currentStart, predictedCycleLen);
    final baselineOvulation = addDays(baselineNextPeriod, -estimatedLutealLen);

    // Check active cycle for Peak LH or BBT thermal shift overrides.
    final activePeakLh = _findPeakLh(
      lhTests,
      currentStart,
      addDays(currentStart, math.max(predictedCycleLen + 14, 45)),
    );
    final activeBbtShift = detectBbtShift(
      dailyLogs,
      afterDate: addDays(currentStart, 4),
    );
    final resolved = _resolveOvulation(
      fallback: baselineOvulation,
      peakLh: activePeakLh,
      bbtShift: activeBbtShift,
    );

    final ovulationDate = resolved.date;
    final nextPeriodStart = resolved.source == OvulationSource.predicted
        ? baselineNextPeriod
        : addDays(ovulationDate, estimatedLutealLen);
    final nextPeriodEnd = addDays(nextPeriodStart, predictedPeriodLen - 1);

    // Widen fertile buffer by 1 day on each side for irregular cycles.
    final preBuffer = isIrregular ? 6 : 5;
    final postBuffer = isIrregular ? 2 : 1;
    final fertileStart = addDays(ovulationDate, -preBuffer);
    final fertileEnd = addDays(ovulationDate, postBuffer);

    final predictedPeriodSet = <String>{};
    final fertileSet = <String>{};
    final ovulationSet = <String>{toIsoDate(ovulationDate)};
    final futurePeriods = <CyclePeriod>[];

    // Active cycle fertile window.
    for (var d = fertileStart;
        !d.isAfter(fertileEnd);
        d = addDays(d, 1)) {
      fertileSet.add(toIsoDate(d));
    }

    // Project next 4 cycles for seamless vertical monthly calendar browsing.
    var cursorStart = nextPeriodStart;
    for (var i = 0; i < 4; i++) {
      final pEnd = addDays(cursorStart, predictedPeriodLen - 1);
      futurePeriods.add(CyclePeriod(start: cursorStart, end: pEnd));
      for (var d = cursorStart; !d.isAfter(pEnd); d = addDays(d, 1)) {
        predictedPeriodSet.add(toIsoDate(d));
      }
      final cycleEndStart = addDays(cursorStart, predictedCycleLen);
      final projOv = addDays(cycleEndStart, -estimatedLutealLen);
      ovulationSet.add(toIsoDate(projOv));
      for (var d = addDays(projOv, -preBuffer);
          !d.isAfter(addDays(projOv, postBuffer));
          d = addDays(d, 1)) {
        fertileSet.add(toIsoDate(d));
      }
      cursorStart = cycleEndStart;
    }

    // Also include historical cycle fertile/ovulation markers for past months.
    for (final hc in historical) {
      final ov = hc.confirmedOvulation ??
          addDays(addDays(hc.end, 1), -estimatedLutealLen);
      ovulationSet.add(toIsoDate(ov));
      for (var d = addDays(ov, -5); !d.isAfter(addDays(ov, 1)); d = addDays(d, 1)) {
        final k = toIsoDate(d);
        if (!loggedPeriodSet.contains(k)) fertileSet.add(k);
      }
    }

    return CyclePrediction(
      periods: effectivePeriods,
      historicalCycles: historical,
      currentCycleStart: currentStart,
      predictedCycleLength: predictedCycleLen,
      predictedPeriodLength: predictedPeriodLen,
      estimatedLutealLength: estimatedLutealLen,
      cycleLengthStdDev: double.parse(stdDev.toStringAsFixed(1)),
      isIrregular: isIrregular,
      predictedNextPeriodStart: nextPeriodStart,
      predictedNextPeriodEnd: nextPeriodEnd,
      ovulationDate: ovulationDate,
      ovulationSource: resolved.source,
      fertileStart: fertileStart,
      fertileEnd: fertileEnd,
      coverlineCelsius: activeBbtShift?.coverlineCelsius,
      bbtShiftStart: activeBbtShift?.shiftStart,
      loggedPeriodSet: loggedPeriodSet,
      predictedPeriodSet: predictedPeriodSet,
      fertileSet: fertileSet,
      ovulationSet: ovulationSet,
      futurePeriods: futurePeriods,
    );
  }

  static DateTime? _findPeakLh(
    List<LhTest> tests,
    DateTime start,
    DateTime end,
  ) {
    final peaks = tests
        .where((t) =>
            t.tag == LhTag.peak || t.tcRatio >= 1.0)
        .where((t) =>
            !dateOnly(t.date).isBefore(start) && !dateOnly(t.date).isAfter(end))
        .toList()
      ..sort((a, b) {
        final cmp = b.tcRatio.compareTo(a.tcRatio);
        return cmp != 0 ? cmp : b.recordedAt.compareTo(a.recordedAt);
      });
    return peaks.isEmpty ? null : dateOnly(peaks.first.date);
  }

  static ({DateTime date, OvulationSource source}) _resolveOvulation({
    required DateTime fallback,
    required DateTime? peakLh,
    required BbtShiftResult? bbtShift,
  }) {
    if (peakLh != null && bbtShift != null) {
      final lhOv = addDays(peakLh, 1);
      if (daysBetween(lhOv, bbtShift.ovulationEstimate).abs() <= 4) {
        return (date: lhOv, source: OvulationSource.lhAndBbtConfirmed);
      }
      // Peak LH gives tighter timing prior; prefer it if recorded cleanly.
      return (date: lhOv, source: OvulationSource.peakLhOverride);
    }
    if (peakLh != null) {
      return (date: addDays(peakLh, 1), source: OvulationSource.peakLhOverride);
    }
    if (bbtShift != null) {
      return (
        date: bbtShift.ovulationEstimate,
        source: OvulationSource.bbtShiftOverride,
      );
    }
    return (date: fallback, source: OvulationSource.predicted);
  }

  /// Generates smooth physiological hormone curves across the active cycle length
  /// aligned to the actual or predicted ovulation day.
  static List<HormonePoint> buildHormoneCurve({
    required int cycleLength,
    required int ovulationDay,
    int samples = 96,
  }) {
    final safeLen = math.max(20, cycleLength).toDouble();
    final ov = ovulationDay.clamp(8, cycleLength - 6).toDouble();
    final out = <HormonePoint>[];

    double gauss(double x, double mu, double sigma) {
      final z = (x - mu) / sigma;
      return math.exp(-0.5 * z * z);
    }

    for (var i = 0; i <= samples; i++) {
      final day = 1.0 + (safeLen - 1.0) * (i / samples);
      final e2 = (0.12 +
              0.82 * gauss(day, ov - 1.4, 2.3) +
              0.38 * gauss(day, ov + 6.5, 3.6))
          .clamp(0.05, 1.0);
      final lh = (0.08 + 0.90 * gauss(day, ov - 0.5, 0.95)).clamp(0.05, 1.0);
      final pdg = (0.08 +
              0.82 * gauss(day, ov + 7.0, 3.9) *
                  (1.0 / (1.0 + math.exp(-(day - ov) * 1.1))))
          .clamp(0.05, 1.0);
      final fsh = (0.28 * gauss(day, 3.5, 2.8) +
              0.50 * gauss(day, ov - 0.3, 1.15) +
              0.14)
          .clamp(0.05, 1.0);
      out.add(
        HormonePoint(
          cycleDay: day,
          estrogen: e2,
          lh: lh,
          progesterone: pdg,
          fsh: fsh,
        ),
      );
    }
    return out;
  }

  /// Calculates gestational age, due date, trimester, and progress (Naegele's rule).
  static PregnancyStatus computePregnancy({
    required UserProfile profile,
    DateTime? referenceDate,
  }) {
    final today = dateOnly(referenceDate ?? todayDate());
    final DateTime dueDate;
    final DateTime lmp;

    if (profile.dueDate != null) {
      dueDate = dateOnly(profile.dueDate!);
      lmp = addDays(dueDate, -280);
    } else {
      lmp = profile.lmpDate != null
          ? dateOnly(profile.lmpDate!)
          : addDays(today, -56);
      dueDate = addDays(lmp, 280);
    }

    final totalDays = daysBetween(lmp, today).clamp(0, 294);
    final weeks = totalDays ~/ 7;
    final rem = totalDays % 7;
    final daysRemaining = math.max(0, daysBetween(today, dueDate));
    final trimester = weeks < 14 ? 1 : (weeks < 28 ? 2 : 3);
    final progress = (totalDays / 280.0).clamp(0.0, 1.0);

    final (title, detail) = _milestoneForWeek(weeks);

    return PregnancyStatus(
      lmpDate: lmp,
      dueDate: dueDate,
      gestationalDays: totalDays,
      weeks: weeks,
      daysRemainder: rem,
      daysRemaining: daysRemaining,
      trimester: trimester,
      progress: progress,
      milestoneTitle: title,
      milestoneDetail: detail,
    );
  }

  static (String, String) _milestoneForWeek(int week) {
    if (week <= 5) {
      return ('Tiny beginnings', 'Implantation and early neural development are underway.');
    } else if (week <= 8) {
      return ('Size of a raspberry', 'A gentle heartbeat and tiny limb buds are forming.');
    } else if (week <= 12) {
      return ('Size of a plum', 'Major organs are developing and energy may gradually return.');
    } else if (week <= 16) {
      return ('Size of an avocado', 'Welcome to the second trimester—facial features refine.');
    } else if (week <= 20) {
      return ('Halfway milestone', 'Anatomy scan window and first gentle flutters may appear.');
    } else if (week <= 24) {
      return ('Size of an ear of corn', 'Hearing develops and sleep-wake cycles become more distinct.');
    } else if (week <= 28) {
      return ('Third trimester starts', 'Baby opens their eyes and lungs practice breathing.');
    } else if (week <= 32) {
      return ('Size of a squash', 'Rapid brain growth and cozy stretching continue.');
    } else if (week <= 36) {
      return ('Getting ready', 'Baby is settling lower and practicing gentle movements.');
    } else {
      return ('Full term window', 'Rest, hydrate, and keep your birth preferences handy.');
    }
  }

  /// Determines the 3-state Smart Period action for [selectedDate] given
  /// existing [periodDays] and the user's [usualPeriodDays] rolling average.
  static SmartPeriodStatus periodActionState({
    required DateTime selectedDate,
    required List<PeriodDay> periodDays,
    required int usualPeriodDays,
  }) {
    final d = dateOnly(selectedDate);
    final usual = usualPeriodDays.clamp(2, 10);
    final set = <String>{for (final p in periodDays) toIsoDate(p.date)};

    if (set.contains(toIsoDate(d))) {
      var runStart = d;
      while (set.contains(toIsoDate(addDays(runStart, -1)))) {
        runStart = addDays(runStart, -1);
      }
      var runEnd = d;
      while (set.contains(toIsoDate(addDays(runEnd, 1)))) {
        runEnd = addDays(runEnd, 1);
      }
      final dayNumber = daysBetween(runStart, d) + 1;
      final runLen = daysBetween(runStart, runEnd) + 1;
      return SmartPeriodStatus(
        state: SmartPeriodState.activePeriod,
        dayNumber: dayNumber,
        usualDays: usual,
        totalDays: math.max(usual, runLen),
        runStart: runStart,
        runEnd: runEnd,
      );
    }

    final yesterday = addDays(d, -1);
    if (set.contains(toIsoDate(yesterday))) {
      var runStart = yesterday;
      while (set.contains(toIsoDate(addDays(runStart, -1)))) {
        runStart = addDays(runStart, -1);
      }
      final dayNumber = daysBetween(runStart, d) + 1;
      return SmartPeriodStatus(
        state: SmartPeriodState.extendOneDay,
        dayNumber: dayNumber,
        usualDays: usual,
        totalDays: math.max(usual, dayNumber),
        runStart: runStart,
        runEnd: yesterday,
      );
    }

    return SmartPeriodStatus(
      state: SmartPeriodState.startNew,
      dayNumber: 1,
      usualDays: usual,
      totalDays: usual,
    );
  }

  /// Extracts up to 2 gentle, plain-language cycle patterns from local logs.
  static List<CyclePattern> analyzePatterns({
    required CyclePrediction prediction,
    required List<DailyLog> dailyLogs,
    required List<LhTest> lhTests,
  }) {
    final patterns = <CyclePattern>[];
    final logByDate = <String, DailyLog>{
      for (final l in dailyLogs) toIsoDate(l.date): l,
    };

    // 1. Pre-period symptoms (1–2 days before period start).
    if (prediction.periods.length >= 2) {
      final symptomCounts = <String, int>{};
      int cyclesWithPreLogs = 0;
      for (final p in prediction.periods) {
        final seen = <String>{};
        bool hasAnyPreLog = false;
        for (final offset in [-2, -1]) {
          final log = logByDate[toIsoDate(addDays(p.start, offset))];
          if (log != null && log.symptoms.isNotEmpty) {
            hasAnyPreLog = true;
            seen.addAll(log.symptoms);
          }
        }
        if (hasAnyPreLog) cyclesWithPreLogs++;
        for (final s in seen) {
          symptomCounts[s] = (symptomCounts[s] ?? 0) + 1;
        }
      }
      if (cyclesWithPreLogs >= 2) {
        final sorted = symptomCounts.entries
            .where((e) => e.value >= 2)
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        if (sorted.isNotEmpty) {
          final topCount = sorted.first.value;
          final topSyms = sorted
              .take(2)
              .where((e) => e.value >= math.max(2, topCount - 1))
              .map((e) => e.key)
              .toList();
          patterns.add(
            CyclePattern(
              kind: CyclePatternKind.prePeriodSymptoms,
              symptoms: topSyms,
              count: topCount,
              total: cyclesWithPreLogs,
            ),
          );
        }
      }
    }

    // 2. Steady cycle length pattern.
    if (prediction.historicalCycles.length >= 2) {
      final recent = prediction.historicalCycles.length > 6
          ? prediction.historicalCycles
              .sublist(prediction.historicalCycles.length - 6)
          : prediction.historicalCycles;
      final lens = recent.map((c) => c.cycleLength).toList();
      final spread = lens.reduce(math.max) - lens.reduce(math.min);
      if (spread <= 4) {
        patterns.add(
          CyclePattern(
            kind: CyclePatternKind.steadyLength,
            days: prediction.predictedCycleLength,
          ),
        );
      }
    }

    // 3. Ovulation timing from confirmed LH/BBT records.
    if (patterns.length < 2) {
      final confirmedDays = <int>[];
      for (final hc in prediction.historicalCycles) {
        if (hc.confirmedOvulation != null) {
          final cd = daysBetween(hc.start, hc.confirmedOvulation!) + 1;
          if (cd >= 8 && cd <= 35) confirmedDays.add(cd);
        }
      }
      if (prediction.ovulationSource != OvulationSource.predicted) {
        final cd = daysBetween(
              prediction.currentCycleStart,
              prediction.ovulationDate,
            ) +
            1;
        if (cd >= 8 && cd <= 35) confirmedDays.add(cd);
      }
      if (confirmedDays.isNotEmpty) {
        final avgOv =
            (confirmedDays.reduce((a, b) => a + b) / confirmedDays.length)
                .round();
        patterns.add(
          CyclePattern(
            kind: CyclePatternKind.ovulationTiming,
            days: avgOv,
          ),
        );
      }
    }

    // 4. Period length consistency fallback when we have at least 2 periods.
    if (patterns.length < 2 && prediction.periods.length >= 2) {
      patterns.add(
        CyclePattern(
          kind: CyclePatternKind.periodLength,
          days: prediction.predictedPeriodLength,
        ),
      );
    }

    return patterns.take(2).toList();
  }

  /// Flags when the latest completed cycle or logged period deviates noticeably
  /// (by default >= 4 days) from the user's rolling prior average.
  static CycleDeviation? detectLatestDeviation(
    CyclePrediction prediction, {
    int minDiffDays = 4,
  }) {
    if (prediction.historicalCycles.length >= 2) {
      final latest = prediction.historicalCycles.last;
      final priors = prediction.historicalCycles.sublist(
        math.max(0, prediction.historicalCycles.length - 6),
        prediction.historicalCycles.length - 1,
      );
      final priorLengths = priors
          .map((c) => c.cycleLength)
          .where((l) => l >= minBaselineCycle && l <= maxBaselineCycle)
          .toList();
      if (priorLengths.isNotEmpty) {
        final avg = (priorLengths.reduce((a, b) => a + b) / priorLengths.length)
            .round();
        final diff = latest.cycleLength - avg;
        if (diff.abs() >= minDiffDays) {
          return CycleDeviation(
            cycleStart: latest.start,
            kind: CycleDeviationKind.cycleLength,
            actualDays: latest.cycleLength,
            usualDays: avg,
            diffDays: diff,
          );
        }
      }
    }

    if (prediction.periods.length >= 2) {
      final latestPeriod = prediction.periods.last;
      final priors = prediction.periods.sublist(
        math.max(0, prediction.periods.length - 6),
        prediction.periods.length - 1,
      );
      final priorDurs = priors
          .map((p) => p.durationDays)
          .where((d) => d >= 1 && d <= 12)
          .toList();
      if (priorDurs.isNotEmpty) {
        final avg =
            (priorDurs.reduce((a, b) => a + b) / priorDurs.length).round();
        final diff = latestPeriod.durationDays - avg;
        if (diff.abs() >= minDiffDays) {
          return CycleDeviation(
            cycleStart: latestPeriod.start,
            kind: CycleDeviationKind.periodLength,
            actualDays: latestPeriod.durationDays,
            usualDays: avg,
            diffDays: diff,
          );
        }
      }
    }

    return null;
  }
}
