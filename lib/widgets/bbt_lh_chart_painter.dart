import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../services/cycle_engine.dart';
import '../theme/luna_theme.dart';
import 'luna_empty_state.dart';

class BbtLhOverlayChart extends StatelessWidget {
  const BbtLhOverlayChart({
    super.key,
    required this.palette,
    required this.prediction,
    required this.dailyLogs,
    required this.lhTests,
    required this.tempUnit,
    this.onLogBbt,
  });

  final LunaPalette palette;
  final CyclePrediction prediction;
  final List<DailyLog> dailyLogs;
  final List<LhTest> lhTests;
  final TempUnit tempUnit;
  final VoidCallback? onLogBbt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final start = prediction.currentCycleStart;
    final cycleLen = math.max(prediction.predictedCycleLength, 24);
    final end = addDays(start, cycleLen - 1);

    final bbtPoints = <int, double>{};
    for (final l in dailyLogs) {
      if (l.bbtCelsius != null && !l.date.isBefore(start) && !l.date.isAfter(end)) {
        bbtPoints[daysBetween(start, l.date) + 1] = l.bbtCelsius!;
      }
    }

    final lhPoints = <int, LhTest>{};
    for (final t in lhTests) {
      if (!t.date.isBefore(start) && !t.date.isAfter(end)) {
        final cd = daysBetween(start, t.date) + 1;
        final existing = lhPoints[cd];
        if (existing == null || t.tcRatio > existing.tcRatio) {
          lhPoints[cd] = t;
        }
      }
    }

    return SizedBox(
      height: 230,
      width: double.infinity,
      child: bbtPoints.isEmpty && lhPoints.isEmpty
          ? LunaEmptyState(
              key: const ValueKey('charts-bbt-empty'),
              palette: palette,
              icon: Icons.thermostat_rounded,
              accentColor: LunaChartColors.progesterone,
              message: l10n.emptyBbtLhBody,
              actionLabel: onLogBbt != null ? l10n.logBbtShort : null,
              onAction: onLogBbt,
              compact: true,
            )
          : CustomPaint(
              painter: _BbtLhPainter(
                palette: palette,
                cycleLength: cycleLen,
                bbtPoints: bbtPoints,
                lhPoints: lhPoints,
                coverlineCelsius: prediction.coverlineCelsius,
                shiftStartDay: prediction.bbtShiftStart != null
                    ? (daysBetween(start, prediction.bbtShiftStart!) + 1)
                    : null,
                ovulationDay: daysBetween(start, prediction.ovulationDate) + 1,
                tempUnit: tempUnit,
              ),
            ),
    );
  }
}

class _BbtLhPainter extends CustomPainter {
  _BbtLhPainter({
    required this.palette,
    required this.cycleLength,
    required this.bbtPoints,
    required this.lhPoints,
    required this.coverlineCelsius,
    required this.shiftStartDay,
    required this.ovulationDay,
    required this.tempUnit,
  });

  final LunaPalette palette;
  final int cycleLength;
  final Map<int, double> bbtPoints;
  final Map<int, LhTest> lhPoints;
  final double? coverlineCelsius;
  final int? shiftStartDay;
  final int ovulationDay;
  final TempUnit tempUnit;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 42.0;
    const rightPad = 34.0;
    const topPad = 18.0;
    const bottomPad = 26.0;
    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;
    final baseY = topPad + chartH;

    // Temperature Y range (in °C)
    double minC = 35.9;
    double maxC = 37.1;
    if (bbtPoints.isNotEmpty) {
      final vals = bbtPoints.values;
      minC = math.min(minC, vals.reduce(math.min) - 0.15);
      maxC = math.max(maxC, vals.reduce(math.max) + 0.15);
    }
    if (coverlineCelsius != null) {
      minC = math.min(minC, coverlineCelsius! - 0.25);
      maxC = math.max(maxC, coverlineCelsius! + 0.35);
    }

    double xForDay(int day) =>
        leftPad + ((day - 1) / math.max(1, cycleLength - 1)) * chartW;
    double yForTemp(double c) =>
        baseY - ((c - minC) / math.max(0.1, maxC - minC)).clamp(0.0, 1.0) * chartH;
    double yForLh(double r) => baseY - (r / 2.0).clamp(0.0, 1.0) * chartH;

    // Thermal shift highlight region.
    if (shiftStartDay != null && shiftStartDay! >= 1 && shiftStartDay! <= cycleLength) {
      final sx = xForDay(shiftStartDay!);
      canvas.drawRect(
        Rect.fromLTRB(sx, topPad, leftPad + chartW, baseY),
        Paint()..color = LunaChartColors.progesterone.withValues(alpha: 0.12),
      );
    }

    // Ovulation vertical guide.
    if (ovulationDay >= 1 && ovulationDay <= cycleLength) {
      final ox = xForDay(ovulationDay);
      final p = Paint()
        ..color = LunaChartColors.ovulationLh.withValues(alpha: 0.5)
        ..strokeWidth = 1.4;
      for (double y = topPad; y < baseY; y += 7) {
        canvas.drawLine(Offset(ox, y), Offset(ox, math.min(y + 4, baseY)), p);
      }
    }

    // Horizontal gridlines & dual axis labels.
    final gridPaint = Paint()
      ..color = palette.border.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final frac = i / 4.0;
      final y = baseY - frac * chartH;
      canvas.drawLine(Offset(leftPad, y), Offset(leftPad + chartW, y), gridPaint);

      final tempC = minC + frac * (maxC - minC);
      final tVal = tempUnit.formatFromCelsius(tempC);
      _drawText(
        canvas,
        tVal.toStringAsFixed(1),
        Offset(2, y - 6),
        palette.textSecondary,
        9.5,
      );

      final lhVal = frac * 2.0;
      _drawText(
        canvas,
        lhVal.toStringAsFixed(1),
        Offset(leftPad + chartW + 5, y - 6),
        LunaChartColors.ovulationInk(palette.brightness),
        9.5,
      );
    }

    // Axis titles.
    _drawText(
      canvas,
      'BBT (${tempUnit.symbol})',
      const Offset(0, 2),
      LunaChartColors.periodInk(palette.brightness),
      9.5,
      bold: true,
    );
    _drawText(
      canvas,
      'T/C',
      Offset(leftPad + chartW + 4, 2),
      LunaChartColors.ovulationInk(palette.brightness),
      9.5,
      bold: true,
    );

    // Draw LH bars first so BBT line sits crisply on top.
    final barW = math.max(5.0, (chartW / cycleLength) * 0.56);
    lhPoints.forEach((day, test) {
      final x = xForDay(day);
      final y = yForLh(test.tcRatio);
      final color = switch (test.tag) {
        LhTag.peak => LunaChartColors.ovulationLh,
        LhTag.high => LunaChartColors.periodEstrogen,
        LhTag.low => LunaChartColors.lhLow,
      };
      canvas.drawRRect(
        RRect.fromLTRBR(
          x - barW / 2,
          y,
          x + barW / 2,
          baseY,
          const Radius.circular(4),
        ),
        Paint()..color = color.withValues(alpha: 0.45),
      );
      canvas.drawCircle(Offset(x, y), 3.4, Paint()..color = color);
    });

    // Draw BBT coverline if detected.
    if (coverlineCelsius != null) {
      final cy = yForTemp(coverlineCelsius!);
      final clPaint = Paint()
        ..color = LunaChartColors.progesterone
        ..strokeWidth = 1.6;
      for (double x = leftPad; x < leftPad + chartW; x += 8) {
        canvas.drawLine(
          Offset(x, cy),
          Offset(math.min(x + 5, leftPad + chartW), cy),
          clPaint,
        );
      }
      _drawText(
        canvas,
        'Coverline ${tempUnit.displayTemp(coverlineCelsius!, decimals: 2)}',
        Offset(leftPad + 4, math.max(topPad + 2, cy - 14)),
        LunaChartColors.progesteroneInk(palette.brightness),
        9.5,
        bold: true,
      );
    }

    // Draw BBT curve line & dots.
    final sortedDays = bbtPoints.keys.toList()..sort();
    if (sortedDays.isNotEmpty) {
      final linePath = Path();
      for (var i = 0; i < sortedDays.length; i++) {
        final d = sortedDays[i];
        final pt = Offset(xForDay(d), yForTemp(bbtPoints[d]!));
        if (i == 0) {
          linePath.moveTo(pt.dx, pt.dy);
        } else {
          linePath.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(
        linePath,
        Paint()
          ..color = LunaChartColors.periodEstrogen
          ..strokeWidth = 2.6
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      for (final d in sortedDays) {
        final pt = Offset(xForDay(d), yForTemp(bbtPoints[d]!));
        canvas.drawCircle(pt, 4.4, Paint()..color = palette.surface);
        canvas.drawCircle(pt, 3.0, Paint()..color = LunaChartColors.periodEstrogen);
      }
    } else if (lhPoints.isEmpty) {
      final tp = TextPainter(
        text: TextSpan(
          text: 'Log BBT temps or scan LH strips to populate your overlay chart',
          style: TextStyle(fontSize: 12, color: palette.textSecondary),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: chartW - 20);
      tp.paint(canvas, Offset(leftPad + (chartW - tp.width) / 2, topPad + chartH / 2 - 14));
    }

    // X-axis cycle day ticks.
    for (var d = 1; d <= cycleLength; d += 5) {
      _drawText(
        canvas,
        'D$d',
        Offset(xForDay(d) - 7, baseY + 7),
        palette.textSecondary,
        9.5,
      );
    }
    _drawText(
      canvas,
      'D$cycleLength',
      Offset(xForDay(cycleLength) - 10, baseY + 7),
      palette.textSecondary,
      9.5,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset,
    Color color,
    double size, {
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _BbtLhPainter oldDelegate) {
    return oldDelegate.palette.id != palette.id ||
        oldDelegate.bbtPoints != bbtPoints ||
        oldDelegate.lhPoints != lhPoints ||
        oldDelegate.tempUnit != tempUnit ||
        oldDelegate.coverlineCelsius != coverlineCelsius;
  }
}
