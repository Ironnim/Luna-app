import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../services/cycle_engine.dart';
import '../theme/luna_theme.dart';
import 'luna_empty_state.dart';
import 'luna_motion.dart';

class HormoneCurveCard extends StatefulWidget {
  const HormoneCurveCard({
    super.key,
    required this.palette,
    required this.prediction,
    required this.activeDate,
    required this.mode,
    this.hasLoggedPeriods = true,
    this.onLogFirstPeriod,
  });

  final LunaPalette palette;
  final CyclePrediction prediction;
  final DateTime activeDate;
  final AppMode mode;
  final bool hasLoggedPeriods;
  final VoidCallback? onLogFirstPeriod;

  @override
  State<HormoneCurveCard> createState() => _HormoneCurveCardState();
}

class _HormoneCurveCardState extends State<HormoneCurveCard>
    with TickerProviderStateMixin {
  late final AnimationController _drawCtrl;
  late final Animation<double> _drawAnim;
  late final AnimationController _pulseCtrl;
  bool _pulsing = false;
  bool _initializedMotion = false;

  @override
  void initState() {
    super.initState();
    _drawCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _drawAnim = CurvedAnimation(
      parent: _drawCtrl,
      curve: Curves.easeOutCubic,
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = lunaReduceMotion(context);
    if (!_initializedMotion) {
      _initializedMotion = true;
      if (reduce) {
        _drawCtrl.value = 1.0;
      } else {
        _drawCtrl.forward();
      }
    }
    if (reduce && _pulsing) {
      _pulseCtrl.stop();
      _pulseCtrl.value = 0.0;
      _pulsing = false;
    } else if (!reduce && !_pulsing) {
      _pulseCtrl.repeat(reverse: true);
      _pulsing = true;
    }
  }

  @override
  void didUpdateWidget(covariant HormoneCurveCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode != widget.mode ||
        oldWidget.hasLoggedPeriods != widget.hasLoggedPeriods ||
        oldWidget.prediction.predictedCycleLength !=
            widget.prediction.predictedCycleLength ||
        oldWidget.prediction.ovulationDate != widget.prediction.ovulationDate) {
      if (lunaReduceMotion(context)) {
        _drawCtrl.value = 1.0;
      } else {
        _drawCtrl.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _drawCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = widget.palette;
    final prediction = widget.prediction;
    final activeDate = widget.activeDate;
    final mode = widget.mode;

    final cycleLen = prediction.predictedCycleLength;
    final rawOvDay =
        daysBetween(prediction.currentCycleStart, prediction.ovulationDate) + 1;
    final ovDay = rawOvDay.clamp(8, cycleLen - 4);
    final rawCd = daysBetween(prediction.currentCycleStart, activeDate) + 1;
    final cd = rawCd.clamp(1, cycleLen);
    final phase = prediction.phaseFor(activeDate);

    final b = widget.palette.brightness;
    final badgeInk = switch (phase) {
      CyclePhase.period => LunaChartColors.periodInk(b),
      CyclePhase.fertile => LunaChartColors.fertileInk(b),
      CyclePhase.ovulation => LunaChartColors.ovulationInk(b),
      CyclePhase.luteal => LunaChartColors.progesteroneInk(b),
      CyclePhase.follicular => LunaChartColors.periodInk(b),
    };
    final badgeColor = switch (phase) {
      CyclePhase.period => LunaChartColors.periodEstrogen,
      CyclePhase.fertile => LunaChartColors.fertileWindow,
      CyclePhase.ovulation => LunaChartColors.ovulationLh,
      CyclePhase.luteal => LunaChartColors.progesterone,
      CyclePhase.follicular => LunaChartColors.periodEstrogen,
    };

    return LunaCard(
      palette: palette,
      radius: 28,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mode == AppMode.ttc
                          ? l10n.curveTitleTtc
                          : l10n.curveTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.hasLoggedPeriods
                          ? l10n.curveSubtitle(
                              localizedPhaseLabel(l10n, phase),
                              prediction.predictedCycleLength,
                            )
                          : l10n.navCalendar,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (widget.hasLoggedPeriods)
                FrostedGlassContainer(
                  palette: palette,
                  borderRadius: BorderRadius.circular(999),
                  blurSigma: 12,
                  opacity: 0.78,
                  borderColor: badgeColor.withValues(alpha: 0.42),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shadows: const [],
                  child: Text(
                    'CD $rawCd',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: badgeInk,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 204,
            width: double.infinity,
            child: !widget.hasLoggedPeriods
                ? LunaEmptyState(
                    key: const ValueKey('home-curve-empty'),
                    palette: palette,
                    icon: Icons.water_drop_outlined,
                    accentColor: LunaChartColors.periodEstrogen,
                    message: l10n.emptyHomeBody,
                    actionLabel: widget.onLogFirstPeriod != null ? l10n.logPeriod : null,
                    actionKey: const ValueKey('empty-home-log-period-btn'),
                    onAction: widget.onLogFirstPeriod,
                    compact: true,
                  )
                : RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_drawAnim, _pulseCtrl]),
                      builder: (context, _) {
                        return CustomPaint(
                    painter: _HormoneCurvePainter(
                      palette: palette,
                      cycleLength: cycleLen,
                      periodLength: prediction.predictedPeriodLength,
                      ovulationDay: ovDay,
                      currentDay: cd,
                      displayDay: rawCd,
                      isTtcMode: mode == AppMode.ttc,
                      drawProgress: _drawAnim.value,
                      pulseValue: _pulseCtrl.value,
                      dayPillText: l10n.dayPill(rawCd),
                      follLabel: l10n.axisFoll,
                      lutealLabel: l10n.axisLuteal,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _LegendDot(
                color: LunaChartColors.periodEstrogen,
                label: l10n.legendPeriod,
              ),
              _LegendDot(
                color: LunaChartColors.fertileWindow,
                label: l10n.legendFertile,
              ),
              _LegendDot(
                color: LunaChartColors.ovulationLh,
                label: mode == AppMode.ttc
                    ? l10n.legendLhPeak
                    : l10n.legendOvulation,
              ),
              _LegendDot(
                color: LunaChartColors.progesterone,
                label: l10n.legendProgesterone,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}

class _HormoneCurvePainter extends CustomPainter {
  _HormoneCurvePainter({
    required this.palette,
    required this.cycleLength,
    required this.periodLength,
    required this.ovulationDay,
    required this.currentDay,
    required this.displayDay,
    required this.isTtcMode,
    required this.drawProgress,
    required this.pulseValue,
    required this.dayPillText,
    required this.follLabel,
    required this.lutealLabel,
  });

  final LunaPalette palette;
  final int cycleLength;
  final int periodLength;
  final int ovulationDay;
  final int currentDay;
  final int displayDay;
  final bool isTtcMode;
  final double drawProgress;
  final double pulseValue;
  final String dayPillText;
  final String follLabel;
  final String lutealLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final topPad = 34.0;
    final bottomPad = 26.0;
    final leftPad = 6.0;
    final rightPad = 6.0;
    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;
    final baseY = topPad + chartH;

    double xForDay(double day) =>
        leftPad + ((day - 1) / math.max(1, cycleLength - 1)) * chartW;
    double yForVal(double v) => baseY - (v.clamp(0.0, 1.0) * chartH);

    // Fixed high-contrast phase background bands (Coral-Pink period, Clear Teal fertile).
    final periodEndX = xForDay(periodLength.toDouble() + 0.4);
    canvas.drawRRect(
      RRect.fromLTRBR(
          leftPad, topPad, periodEndX, baseY, const Radius.circular(12)),
      Paint()..color = LunaChartColors.periodEstrogen.withValues(alpha: 0.14),
    );

    final fertileStartX =
        xForDay((ovulationDay - 5).clamp(1, cycleLength).toDouble());
    final fertileEndX =
        xForDay((ovulationDay + 1).clamp(1, cycleLength).toDouble());
    canvas.drawRRect(
      RRect.fromLTRBR(
          fertileStartX, topPad, fertileEndX, baseY, const Radius.circular(12)),
      Paint()..color = LunaChartColors.fertileWindow.withValues(alpha: 0.16),
    );

    // Subtle baseline & mid gridlines.
    final gridPaint = Paint()
      ..color = palette.border.withValues(alpha: 0.65)
      ..strokeWidth = 1;
    canvas.drawLine(
        Offset(leftPad, baseY), Offset(leftPad + chartW, baseY), gridPaint);
    canvas.drawLine(
      Offset(leftPad, topPad + chartH * 0.5),
      Offset(leftPad + chartW, topPad + chartH * 0.5),
      gridPaint..color = palette.border.withValues(alpha: 0.35),
    );

    final points = CycleEngine.buildHormoneCurve(
      cycleLength: cycleLength,
      ovulationDay: ovulationDay,
      samples: 100,
    );

    Path buildPath(double Function(HormonePoint) sel) {
      final path = Path();
      for (var i = 0; i < points.length; i++) {
        final x = xForDay(points[i].cycleDay);
        final y = yForVal(sel(points[i]));
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          final prevX = xForDay(points[i - 1].cycleDay);
          final prevY = yForVal(sel(points[i - 1]));
          final midX = (prevX + x) * 0.5;
          path.cubicTo(midX, prevY, midX, y, x, y);
        }
      }
      return path;
    }

    final estPath = buildPath((p) => p.estrogen);
    final lhPath = buildPath((p) => p.lh);
    final progPath = buildPath((p) => p.progesterone);

    // Clip curves smoothly from left to right as drawProgress animates 0 → 1.
    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(
        leftPad - 4,
        topPad - 10,
        (chartW + 8) * drawProgress.clamp(0.0, 1.0),
        chartH + 20,
      ),
    );

    final fillPath = Path.from(isTtcMode ? lhPath : estPath)
      ..lineTo(leftPad + chartW, baseY)
      ..lineTo(leftPad, baseY)
      ..close();
    final fillGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isTtcMode
          ? [
              LunaChartColors.ovulationLh.withValues(alpha: 0.30),
              LunaChartColors.ovulationLh.withValues(alpha: 0.02),
            ]
          : [
              LunaChartColors.periodEstrogen.withValues(alpha: 0.25),
              LunaChartColors.fertileWindow.withValues(alpha: 0.04),
            ],
    ).createShader(Rect.fromLTWH(leftPad, topPad, chartW, chartH));
    canvas.drawPath(fillPath, Paint()..shader = fillGradient);

    // Progesterone: Warm Golden Amber (#F2A65A)
    canvas.drawPath(
      progPath,
      Paint()
        ..color = LunaChartColors.progesterone.withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // Estrogen: Coral-Pink (#F0627D)
    canvas.drawPath(
      estPath,
      Paint()
        ..color = LunaChartColors.periodEstrogen
        ..style = PaintingStyle.stroke
        ..strokeWidth = isTtcMode ? 2.4 : 3.2
        ..strokeCap = StrokeCap.round,
    );

    // Ovulation / LH Peak: Periwinkle / Indigo-Blue (#6C7BFF)
    canvas.drawPath(
      lhPath,
      Paint()
        ..color = LunaChartColors.ovulationLh
        ..style = PaintingStyle.stroke
        ..strokeWidth = isTtcMode ? 3.5 : 2.7
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    // Dashed ovulation vertical marker.
    final ovX = xForDay(ovulationDay.toDouble());
    final dashPaint = Paint()
      ..color = LunaChartColors.ovulationLh.withValues(alpha: 0.55)
      ..strokeWidth = 1.4;
    for (double y = topPad + 4; y < baseY; y += 7) {
      canvas.drawLine(
          Offset(ovX, y), Offset(ovX, math.min(y + 4, baseY)), dashPaint);
    }

    // Active Cycle Day marker dot with breathing halo pulse + floating Coral-Pink pill.
    final activePoint = points.reduce(
      (a, b) => (a.cycleDay - currentDay).abs() < (b.cycleDay - currentDay).abs()
          ? a
          : b,
    );
    final activeX = xForDay(currentDay.toDouble());
    final activeVal = isTtcMode
        ? activePoint.lh
        : math.max(activePoint.estrogen, activePoint.lh * 0.9);
    final activeY = yForVal(activeVal);
    final markerColor = isTtcMode
        ? LunaChartColors.ovulationLh
        : LunaChartColors.periodEstrogen;

    final revealAlpha = ((drawProgress - 0.35) / 0.65).clamp(0.0, 1.0);
    if (revealAlpha > 0.01) {
      canvas.drawLine(
        Offset(activeX, activeY),
        Offset(activeX, baseY),
        Paint()
          ..color = palette.textPrimary.withValues(alpha: 0.18 * revealAlpha)
          ..strokeWidth = 1.2,
      );

      final haloRadius = 9.0 + pulseValue * 7.5;
      final haloAlpha = (0.34 - pulseValue * 0.22) * revealAlpha;
      canvas.drawCircle(
        Offset(activeX, activeY),
        haloRadius,
        Paint()..color = markerColor.withValues(alpha: haloAlpha),
      );
      canvas.drawCircle(
        Offset(activeX, activeY),
        7.5,
        Paint()..color = palette.surface.withValues(alpha: revealAlpha),
      );
      canvas.drawCircle(
        Offset(activeX, activeY),
        5.0,
        Paint()..color = markerColor.withValues(alpha: revealAlpha),
      );

      final pillText = TextPainter(
        text: TextSpan(
          text: dayPillText,
          style: TextStyle(
            color: Colors.white.withValues(alpha: revealAlpha),
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final pillW = pillText.width + 18;
      const pillH = 23.0;
      final pillLeft = (activeX - pillW / 2)
          .clamp(leftPad, size.width - rightPad - pillW);
      final pillTop =
          math.max(1.0, activeY - 37.0 - pulseValue * 2.5);
      final pillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(pillLeft, pillTop, pillW, pillH),
        const Radius.circular(999),
      );
      canvas.drawRRect(
        pillRect,
        Paint()..color = markerColor.withValues(alpha: revealAlpha),
      );
      pillText.paint(
        canvas,
        Offset(pillLeft + 9, pillTop + (pillH - pillText.height) / 2),
      );
    }

    void drawAxisLabel(String text, double x, Color color, {bool bold = false}) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: 10,
            color: color,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final clampedX =
          (x - tp.width / 2).clamp(leftPad, size.width - rightPad - tp.width);
      tp.paint(canvas, Offset(clampedX, baseY + 7));
    }

    drawAxisLabel(
      'CD 1',
      xForDay(1),
      LunaChartColors.periodInk(palette.brightness),
      bold: true,
    );
    drawAxisLabel(
      follLabel,
      xForDay((periodLength + (ovulationDay - 5)) / 2),
      palette.textSecondary,
    );
    drawAxisLabel(
      'Ov D$ovulationDay',
      ovX,
      LunaChartColors.ovulationInk(palette.brightness),
      bold: true,
    );
    drawAxisLabel(
      lutealLabel,
      xForDay((ovulationDay + cycleLength) / 2),
      palette.textSecondary,
    );
    drawAxisLabel(
      'D$cycleLength',
      xForDay(cycleLength.toDouble()),
      palette.textSecondary,
    );
  }

  @override
  bool shouldRepaint(covariant _HormoneCurvePainter oldDelegate) {
    return oldDelegate.palette.id != palette.id ||
        oldDelegate.cycleLength != cycleLength ||
        oldDelegate.ovulationDay != ovulationDay ||
        oldDelegate.currentDay != currentDay ||
        oldDelegate.isTtcMode != isTtcMode ||
        oldDelegate.drawProgress != drawProgress ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.dayPillText != dayPillText ||
        oldDelegate.follLabel != follLabel ||
        oldDelegate.lutealLabel != lutealLabel;
  }
}
