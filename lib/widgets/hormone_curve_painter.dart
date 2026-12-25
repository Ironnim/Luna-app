import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/cycle_engine.dart';
import '../theme/luna_theme.dart';
import 'luna_motion.dart';

class HormoneCurveCard extends StatefulWidget {
  const HormoneCurveCard({
    super.key,
    required this.palette,
    required this.prediction,
    required this.activeDate,
    required this.mode,
  });

  final LunaPalette palette;
  final CyclePrediction prediction;
  final DateTime activeDate;
  final AppMode mode;

  @override
  State<HormoneCurveCard> createState() => _HormoneCurveCardState();
}

class _HormoneCurveCardState extends State<HormoneCurveCard>
    with TickerProviderStateMixin {
  late final AnimationController _drawCtrl;
  late final Animation<double> _drawAnim;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _drawCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    );
    _drawAnim = CurvedAnimation(
      parent: _drawCtrl,
      curve: Curves.easeOutCubic,
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..repeat(reverse: true);
    _drawCtrl.forward();
  }

  @override
  void didUpdateWidget(covariant HormoneCurveCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode != widget.mode ||
        oldWidget.prediction.predictedCycleLength !=
            widget.prediction.predictedCycleLength ||
        oldWidget.prediction.ovulationDate != widget.prediction.ovulationDate) {
      _drawCtrl.forward(from: 0.0);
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

    final badgeColor = switch (phase) {
      CyclePhase.period => palette.accentPeriod,
      CyclePhase.fertile => palette.accentFertile,
      CyclePhase.ovulation => palette.accentOvulation,
      CyclePhase.luteal => palette.accentLuteal,
      CyclePhase.follicular => palette.primary,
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
                          ? 'LH & Hormone Curve'
                          : 'Cycle & Hormone Curve',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${phase.label} · ${prediction.predictedCycleLength}-day cycle',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              FrostedGlassContainer(
                palette: palette,
                borderRadius: BorderRadius.circular(999),
                blurSigma: 12,
                opacity: 0.72,
                borderColor: badgeColor.withValues(alpha: 0.3),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shadows: const [],
                child: Text(
                  'CD $rawCd',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 204,
            width: double.infinity,
            child: RepaintBoundary(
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
              _LegendDot(color: palette.accentPeriod, label: 'Period'),
              _LegendDot(color: palette.accentFertile, label: 'Fertile Window'),
              _LegendDot(
                color: palette.accentOvulation,
                label: mode == AppMode.ttc ? 'LH Surge / Peak' : 'Ovulation',
              ),
              _LegendDot(color: palette.accentLuteal, label: 'Progesterone'),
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

    // Soft phase background bands.
    final periodEndX = xForDay(periodLength.toDouble() + 0.4);
    canvas.drawRRect(
      RRect.fromLTRBR(
          leftPad, topPad, periodEndX, baseY, const Radius.circular(12)),
      Paint()..color = palette.accentPeriod.withValues(alpha: 0.11),
    );

    final fertileStartX =
        xForDay((ovulationDay - 5).clamp(1, cycleLength).toDouble());
    final fertileEndX =
        xForDay((ovulationDay + 1).clamp(1, cycleLength).toDouble());
    canvas.drawRRect(
      RRect.fromLTRBR(
          fertileStartX, topPad, fertileEndX, baseY, const Radius.circular(12)),
      Paint()..color = palette.accentFertile.withValues(alpha: 0.12),
    );

    // Subtle baseline & mid gridlines.
    final gridPaint = Paint()
      ..color = palette.border.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    canvas.drawLine(
        Offset(leftPad, baseY), Offset(leftPad + chartW, baseY), gridPaint);
    canvas.drawLine(
      Offset(leftPad, topPad + chartH * 0.5),
      Offset(leftPad + chartW, topPad + chartH * 0.5),
      gridPaint..color = palette.border.withValues(alpha: 0.3),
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
              palette.accentOvulation.withValues(alpha: 0.30),
              palette.accentOvulation.withValues(alpha: 0.02),
            ]
          : [
              palette.primary.withValues(alpha: 0.25),
              palette.accentFertile.withValues(alpha: 0.04),
            ],
    ).createShader(Rect.fromLTWH(leftPad, topPad, chartW, chartH));
    canvas.drawPath(fillPath, Paint()..shader = fillGradient);

    canvas.drawPath(
      progPath,
      Paint()
        ..color = palette.accentLuteal.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      estPath,
      Paint()
        ..color = isTtcMode
            ? palette.accentFertile.withValues(alpha: 0.82)
            : palette.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = isTtcMode ? 2.4 : 3.2
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      lhPath,
      Paint()
        ..color = palette.accentOvulation
        ..style = PaintingStyle.stroke
        ..strokeWidth = isTtcMode ? 3.4 : 2.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    // Dashed ovulation vertical marker.
    final ovX = xForDay(ovulationDay.toDouble());
    final dashPaint = Paint()
      ..color = palette.accentOvulation.withValues(alpha: 0.5)
      ..strokeWidth = 1.4;
    for (double y = topPad + 4; y < baseY; y += 7) {
      canvas.drawLine(
          Offset(ovX, y), Offset(ovX, math.min(y + 4, baseY)), dashPaint);
    }

    // Active Cycle Day marker dot with breathing halo pulse + floating pill.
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
    final markerColor = isTtcMode ? palette.accentOvulation : palette.primary;

    final revealAlpha = ((drawProgress - 0.35) / 0.65).clamp(0.0, 1.0);
    if (revealAlpha > 0.01) {
      canvas.drawLine(
        Offset(activeX, activeY),
        Offset(activeX, baseY),
        Paint()
          ..color = palette.textPrimary.withValues(alpha: 0.18 * revealAlpha)
          ..strokeWidth = 1.2,
      );

      // Gentle breathing outer halo pulse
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

      // Floating Day pill with subtle bob synced to breathing pulse
      final pillText = TextPainter(
        text: TextSpan(
          text: 'Day $displayDay',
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

    // X-axis phase labels.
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

    drawAxisLabel('CD 1', xForDay(1), palette.accentPeriod, bold: true);
    drawAxisLabel('Foll.',
        xForDay((periodLength + (ovulationDay - 5)) / 2), palette.textSecondary);
    drawAxisLabel('Ov D$ovulationDay', ovX, palette.accentOvulation, bold: true);
    drawAxisLabel('Luteal', xForDay((ovulationDay + cycleLength) / 2),
        palette.textSecondary);
    drawAxisLabel(
        'D$cycleLength', xForDay(cycleLength.toDouble()), palette.textSecondary);
  }

  @override
  bool shouldRepaint(covariant _HormoneCurvePainter oldDelegate) {
    return oldDelegate.palette.id != palette.id ||
        oldDelegate.cycleLength != cycleLength ||
        oldDelegate.ovulationDay != ovulationDay ||
        oldDelegate.currentDay != currentDay ||
        oldDelegate.isTtcMode != isTtcMode ||
        oldDelegate.drawProgress != drawProgress ||
        oldDelegate.pulseValue != pulseValue;
  }
}
